import 'package:trailmark/app.dart';
import 'package:trailmark/data/mock_seed.dart';
import 'package:trailmark/domain/community.dart';
import 'package:trailmark/domain/hike.dart';
import 'package:trailmark/domain/plan.dart';
import 'package:trailmark/domain/trail.dart';
import 'package:trailmark/presentation/cubits/walk_cubit.dart';

import 'support/test_app.dart';

const _trail = Trail(
  id: 't',
  name: 'Ridge',
  region: 'North',
  about: '',
  km: 9,
  difficulty: Difficulty.hard,
  elevation: [100, 400, 300, 600],
  features: [TrailFeature.summit],
  firstMonth: 11,
  lastMonth: 2,
);

Hike _hike(
  DateTime date, {
  double km = 5,
  int minutes = 60,
  bool done = true,
}) => Hike(
  id: '$date',
  trailId: 't',
  trailName: 'Ridge',
  km: km,
  gain: 200,
  summit: 600,
  minutes: minutes,
  date: date,
  finished: done,
);

PlannedHike _plan(DateTime start, {int people = 1}) =>
    PlannedHike(id: 'p$start', trailId: 't', start: start, people: people);

void main() {
  smokeTest(
    name: 'trailmark',
    seed: mockSeed,
    app: (s) => TrailMarkApp(services: s),
  );

  group('trail', () {
    test('gain sums uphill steps and drives the estimate', () {
      expect(_trail.gain, 600);
      expect(_trail.estimate(), const Duration(minutes: 168));
      expect(
        _trail.estimate(Pace.brisk),
        lessThan(_trail.estimate(Pace.relaxed)),
      );
    });

    test('interpolates altitude, partial gain and grade', () {
      expect(_trail.altitudeAt(1.5), 250);
      expect(_trail.altitudeAt(99), 600);
      expect(_trail.gainUntil(1.5), 150);
      expect(_trail.gainUntil(6), 300);
      expect(_trail.gradeAt(1), closeTo(0.1, 1e-9));
    });

    test('season can wrap around the new year', () {
      expect(_trail.inSeason(12), isTrue);
      expect(_trail.inSeason(2), isTrue);
      expect(_trail.inSeason(6), isFalse);
    });

    test('filters combine', () {
      int count(TrailQuery q) =>
          q.apply([_trail], month: 6, rating: (_) => 0).length;
      expect(count(const TrailQuery(difficulty: Difficulty.hard)), 1);
      expect(count(const TrailQuery(length: LengthRange.short)), 0);
      expect(count(const TrailQuery(features: {TrailFeature.summit})), 1);
      expect(
        count(
          const TrailQuery(features: {TrailFeature.summit, TrailFeature.lake}),
        ),
        0,
      );
      expect(count(const TrailQuery(inSeason: true)), 0);
      expect(count(const TrailQuery(text: 'south')), 0);
    });

    test('simulated walking time agrees with the estimate', () {
      var km = 0.0;
      var minutes = 0;
      while (km < _trail.km) {
        km += WalkCubit.speedAt(_trail, km, Pace.steady) / 60;
        minutes++;
      }
      expect(minutes, closeTo(_trail.estimate().inMinutes, 4));
    });
  });

  group('plans', () {
    test('days are longer in summer', () {
      final june = daylight(DateTime(2026, 6, 21));
      final december = daylight(DateTime(2026, 12, 21));
      expect(june.sunset.difference(june.sunrise).inHours, 15);
      expect(december.sunset.difference(december.sunrise).inHours, 8);
    });

    test('light risk compares the finish with sunset', () {
      final day = DateTime(2026, 12, 21);
      LightRisk at(int hour) => _plan(
        day.add(Duration(hours: hour)),
      ).lightRisk(_trail, Pace.steady, const Duration(hours: 1));
      expect(at(9), LightRisk.fine);
      expect(at(13), LightRisk.tight);
      expect(at(15), LightRisk.dark);
      final latest = PlannedHike.latestStart(
        _trail,
        day,
        Pace.steady,
        const Duration(hours: 1),
      );
      expect(
        _plan(latest).lightRisk(_trail, Pace.steady, const Duration(hours: 1)),
        LightRisk.fine,
      );
    });

    test('one plan per day, in the future', () {
      final now = DateTime(2026, 5, 1, 12);
      final taken = _plan(DateTime(2026, 5, 9, 8));
      String? check(DateTime start, {String? ignore}) => PlannedHike.validate(
        start,
        now: now,
        existing: [taken],
        ignoreId: ignore,
      );
      expect(check(DateTime(2026, 5, 1, 11)), isNotNull);
      expect(check(DateTime(2026, 5, 9, 15)), contains('that day'));
      expect(check(DateTime(2026, 5, 9, 15), ignore: taken.id), isNull);
    });

    test('packing scales with people, season and terrain', () {
      List<String> names(DateTime start, int people) => packingList(
        _trail,
        _plan(start, people: people),
        Pace.steady,
      ).map((i) => i.name).toList();
      expect(names(DateTime(2026, 7, 1, 9), 2), contains('Water, 3 L'));
      final winter = names(DateTime(2026, 12, 1, 14), 1);
      expect(winter, containsAll(['Head torch', 'Warm layer and gloves']));
      expect(winter, contains('Trekking poles'));
      expect(names(DateTime(2026, 7, 1, 9), 1), isNot(contains('Head torch')));
    });
  });

  group('log', () {
    final now = DateTime(2026, 5, 13); // Wednesday

    test('week streak survives an empty current week', () {
      final stats = HikeStats([
        _hike(DateTime(2026, 5, 9)),
        _hike(DateTime(2026, 4, 28)),
        _hike(DateTime(2026, 4, 14)),
      ], now);
      expect(stats.weekStreak, 2);
      expect(HikeStats([_hike(now)], now).weekStreak, 1);
      expect(HikeStats([], now).weekStreak, 0);
    });

    test('best time ignores unfinished walks', () {
      final stats = HikeStats([
        _hike(DateTime(2026, 5, 1), minutes: 80),
        _hike(DateTime(2026, 5, 2), minutes: 30, done: false),
      ], now);
      expect(stats.bestMinutes('t'), 80);
      expect(stats.bestMinutes('x'), isNull);
    });

    test('challenges count both boundary days', () {
      final challenge = Challenge(
        id: 'c',
        title: '',
        kind: ChallengeKind.distance,
        target: 10,
        start: DateTime(2026, 5, 1),
        end: DateTime(2026, 5, 31),
      );
      final hikes = [
        _hike(DateTime(2026, 5, 1, 6)),
        _hike(DateTime(2026, 5, 31, 23)),
        _hike(DateTime(2026, 6, 1)),
      ];
      expect(challenge.value(hikes), 10);
      expect(challenge.isDone(hikes), isTrue);
    });
  });

  test('conditions expire after two weeks', () {
    ConditionReport report(int daysAgo) => ConditionReport(
      id: '$daysAgo',
      trailId: 't',
      status: TrailStatus.icy,
      note: '',
      author: '',
      date: DateTime(2026, 5, 20).subtract(Duration(days: daysAgo)),
    );
    final now = DateTime(2026, 5, 20);
    expect(currentCondition([report(15)], 't', now), isNull);
    expect(currentCondition([report(9), report(2)], 't', now)!.id, '2');
  });

  test('reviews need a hike and are limited to one', () {
    expect(reviewBlocker('t', const [], const []), contains('Log'));
    expect(reviewBlocker('t', const [], const ['t']), isNull);
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'trailmark',
      seed: mockSeed,
      app: (s) => TrailMarkApp(services: s),
    );
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('walks a trail to the end and logs it', (tester) async {
    await launch(tester);
    await tester.enterText(find.byType(TextField), 'pinecone');
    await settle(tester);
    await tester.open(find.text('Pinecone Path').last);
    await tester.open(find.text('Start hike'));
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(seconds: 10));
    }
    expect(find.text('You made it'), findsOneWidget);
    await tester.open(find.text('Save hike'));
    expect(find.text('Hike complete'), findsOneWidget);
    expect(find.text('2.6 km'), findsWidgets);
    await finish(tester);
  });

  testWidgets('ticks off packing and deletes a plan with undo', (tester) async {
    await launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Beacon Hill at Dawn'));
    expect(find.textContaining('Packing, 2 of'), findsOneWidget);
    await tester.open(find.text('Snacks'));
    expect(find.textContaining('Packing, 3 of'), findsOneWidget);
    await tester.open(find.byTooltip('Delete plan'));
    expect(find.text('Beacon Hill at Dawn'), findsNothing);
    await tester.open(find.text('Undo'));
    expect(find.text('Beacon Hill at Dawn'), findsOneWidget);
    await finish(tester);
  });
}
