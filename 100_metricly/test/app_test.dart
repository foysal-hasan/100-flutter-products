import 'package:metricly/app.dart';
import 'package:metricly/data/mappers.dart';
import 'package:metricly/data/mock_seed.dart';
import 'package:metricly/domain/access.dart';
import 'package:metricly/domain/insight.dart';
import 'package:metricly/domain/library.dart';
import 'package:metricly/domain/metric.dart';
import 'package:metricly/domain/period.dart';
import 'package:metricly/domain/product.dart';
import 'package:metricly/presentation/widgets/trend_painter.dart';

import 'support/test_app.dart';
import 'package:metricly/domain/alert.dart';

DailyStat _stat(
  DateTime date, {
  Channel channel = Channel.organic,
  int visitors = 100,
  int orders = 10,
  int? revenue,
}) => DailyStat(
  id: '$date$channel',
  date: date,
  channel: channel,
  device: Device.mobile,
  visitors: visitors,
  productViews: visitors ~/ 2,
  carts: visitors ~/ 5,
  checkouts: orders * 2,
  orders: orders,
  revenue: revenue ?? orders * 1000,
);

// A Wednesday.
final _last = DateTime(2026, 4, 15);

/// Steady results for [days] days ending on [_last].
List<DailyStat> _steady(int days, {Map<int, int> orders = const {}}) => [
  for (var i = 0; i < days; i++)
    _stat(addDays(_last, -i), orders: orders[i] ?? 10),
];

void main() {
  smokeTest(
    name: 'metricly',
    seed: mockSeed,
    app: (s) => MetriclyApp(services: s),
  );

  group('metrics', () {
    test('ratios are weighted and safe when empty', () {
      final stats = [
        _stat(_last),
        _stat(_last, channel: Channel.paid, visitors: 300),
      ];
      expect(total(stats, Metric.conversion), 0.05);
      expect(total(stats, Metric.orderValue), 1000);
      expect(total([], Metric.conversion), 0);
      expect(change(5, 0), isNull);
      expect(change(15, 10), 0.5);
      expect(changeText(null), 'new');
    });
  });

  group('periods', () {
    test('previous and last year keep length and weekday', () {
      final p = Period.lastDays(30, _last);
      expect(p.days, 30);
      expect(p.previous.days, 30);
      expect(addDays(p.previous.end, 1), p.start);
      expect(p.lastYear.start.weekday, p.start.weekday);
    });

    test('weeks follow the chosen first day and empty days count as 0', () {
      final p = Period.lastDays(10, _last);
      final stats = [_stat(_last)];
      final monday = series(stats, Metric.orders, p, grain: Grain.week);
      expect(monday.map((e) => e.date.day), [6, 13]);
      expect(monday.map((e) => e.value), [0, 10]);
      final sunday = series(
        stats,
        Metric.orders,
        p,
        grain: Grain.week,
        mondayFirst: false,
      );
      expect(sunday.map((e) => e.date.day), [6, 12]);
      expect(series(stats, Metric.orders, p), hasLength(10));
    });

    test('cut-off weeks can be left out of charts', () {
      final weeks = series(
        _steady(40),
        Metric.orders,
        Period.lastDays(30, _last),
        grain: Grain.week,
        wholeOnly: true,
      );
      expect(weeks.map((w) => w.value).toSet(), {70});
      expect(weeks.last.date, DateTime(2026, 4, 6));
    });

    test('months cross the year boundary', () {
      final p = Period(DateTime(2025, 12, 20), DateTime(2026, 1, 5));
      final months = series(
        [_stat(DateTime(2025, 12, 31)), _stat(DateTime(2026, 1, 1))],
        Metric.orders,
        p,
        grain: Grain.month,
      );
      expect(months.map((m) => m.value), [10, 10]);
      expect(months.first.date, p.start);
    });
  });

  group('insights', () {
    test('finds a broken day and leaves normal ones alone', () {
      final found = findAnomalies(
        _steady(80, orders: {3: 4, 5: 11}),
        Metric.orders,
        Period.lastDays(14, _last),
      );
      expect(found.single.point.date, addDays(_last, -3));
      expect(found.single.isGood, isFalse);
      expect(
        findAnomalies(_steady(20), Metric.orders, Period.lastDays(14, _last)),
        isEmpty,
        reason: 'too little history',
      );
    });

    test('drivers are sorted by size of the move', () {
      final p = Period.lastDays(1, _last);
      final result = drivers(
        [
          _stat(_last, orders: 12),
          _stat(addDays(_last, -1)),
          _stat(_last, channel: Channel.paid, orders: 1),
          _stat(addDays(_last, -1), channel: Channel.paid),
        ],
        Metric.orders,
        p,
        p.previous,
      );
      expect(result.first.label, 'Paid ads');
      expect(result.first.delta, -9);
      expect(result.fold<double>(0, (s, d) => s + d.delta), -7);
    });

    test('funnel names the biggest leak', () {
      final steps = funnel([_stat(_last)]);
      expect(steps.last.ofFirst, 0.1);
      expect(biggestLeak(steps).label, 'Added to cart');
      expect(funnel([]).last.ofPrevious, 0);
    });

    test('retention is weighted and ignores young cohorts', () {
      Cohort cohort(int size, List<int> active) =>
          Cohort(id: '$size', month: _last, size: size, active: active);
      final cohorts = [
        cohort(100, [100, 50]),
        cohort(300, [300, 60]),
        cohort(500, [500]),
      ];
      expect(averageRetention(cohorts, 1), 0.275);
      expect(averageRetention(cohorts, 2), isNull);
    });
  });

  group('goals', () {
    test('project the rest of the month from the last four weeks', () {
      const goal = Goal(id: 'g', metric: Metric.orders, target: 300);
      final p = goal.progress(_steady(60), _last);
      expect(p.value, 150);
      expect(p.daysLeft, 15);
      expect(p.projected, 300);
      expect(p.state, GoalState.onTrack);
      expect(p.neededPerDay, 10);
    });

    test('state depends on the projection', () {
      GoalState state(double target) => Goal(
        id: 'g',
        metric: Metric.orders,
        target: target,
      ).progress(_steady(60), _last).state;
      expect(state(150), GoalState.reached);
      expect(state(320), GoalState.atRisk);
      expect(state(400), GoalState.behind);
    });

    test('quarters start in the right month', () {
      final q = GoalSpan.quarter.of(DateTime(2026, 12, 24));
      expect(q, Period(DateTime(2026, 10), DateTime(2026, 12, 31)));
    });
  });

  test('alert rules compare with a value or the week before', () {
    final stats = _steady(30, orders: {2: 5});
    final p = Period.lastDays(10, _last);
    AlertRule rule(Condition c, double t) =>
        AlertRule(id: 'a', metric: Metric.orders, condition: c, threshold: t);
    expect(
      rule(Condition.below, 6).hits(stats, p).single.date,
      addDays(_last, -2),
    );
    expect(rule(Condition.drops, 0.4).hits(stats, p), hasLength(1));
    expect(rule(Condition.drops, 0.5).hits(stats, p), isEmpty);
    expect(rule(Condition.below, 5).hits(stats, p), isEmpty);
    expect(
      rule(Condition.below, 6).hits(const [], p),
      isEmpty,
      reason: 'missing days are not zero',
    );
  });

  test('stock lasts by the pace of four weeks', () {
    Product product(int stock, List<int> units) => Product(
      id: 'p',
      name: '',
      category: '',
      cents: 500,
      stock: stock,
      weeklyUnits: units,
      weeklyViews: const [100, 100, 100, 100, 100],
    );
    final p = product(20, const [7, 14, 14, 14, 14]);
    expect(p.daysOfStock, 10);
    expect(p.revenue(4), 28000);
    expect(p.viewToOrder(4), 0.14);
    expect(product(5, const [0, 0, 0, 0]).daysOfStock, isNull);
  });

  test('axis limits are round and start at zero when useful', () {
    final scale = AxisScale.of([0, 47]);
    expect((scale.min, scale.max, scale.step), (0, 60, 20));
    expect(AxisScale.of([90, 100]).min, 90);
    expect(AxisScale.of([0, 0]).max, 1);
  });

  test('CSV quotes names and writes money in dollars', () {
    final csv = seriesToCsv(Metric.revenue, {
      'A "b"': [Point(_last, 12345)],
    });
    expect(csv, contains('"A ""b"""'));
    expect(csv, contains('2026-04-15,123.45'));
  });

  test('reports survive a JSON round trip', () {
    final report = SavedReport(
      id: 'r',
      name: 'R',
      owner: 'O',
      query: Query(
        custom: Period(DateTime(2026), _last),
        channel: Channel.email,
      ),
    );
    expect(reportFromJson(reportToJson(report)), report);
  });

  Future<void> start(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'metricly',
    seed: mockSeed,
    app: (s) => MetriclyApp(services: s),
  );

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('saves a report from Explore', (tester) async {
    await start(tester);
    await tester.tap(find.text('Explore'));
    await settle(tester);
    await tester.open(find.byTooltip('Save report'));
    await tester.enterText(find.byType(TextFormField).first, 'Board update');
    await tester.open(find.text('Save'));
    await tester.tap(find.text('Workspace'));
    await settle(tester);
    await tester.open(find.text('Board update'));
    expect(find.textContaining('by Alex Morgan'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('viewers cannot edit', (tester) async {
    await start(tester);
    await tester.open(find.byTooltip('Settings'));
    await tester.open(find.text('Viewer'));
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Explore'));
    await settle(tester);
    expect(find.byTooltip('Save report'), findsNothing);
    await tester.tap(find.text('Workspace'));
    await settle(tester);
    expect(find.text('Audit'), findsNothing);
    await finish(tester);
  });
}
