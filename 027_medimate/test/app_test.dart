import 'package:medimate/app.dart';
import 'package:medimate/data/mock_seed.dart';
import 'package:medimate/domain/alerts.dart';
import 'package:medimate/domain/care.dart';
import 'package:medimate/domain/dose.dart';
import 'package:medimate/domain/dose_book.dart';
import 'package:medimate/domain/medication.dart';
import 'package:medimate/domain/report.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'medimate',
    seed: mockSeed,
    app: (s) => MediMateApp(services: s),
  );

  /// A Monday, 10:00.
  final now = DateTime(2026, 6, 15, 10);

  Medication med({
    String id = 'm',
    Repeat repeat = Repeat.daily,
    List<int> times = const [480, 1200],
    List<int> weekdays = const [],
    int intervalDays = 3,
    double stock = 9,
    double quantity = 1,
    DateTime? start,
    DateTime? end,
    DateTime? pausedFrom,
    int? minHours,
    int? max,
  }) => Medication(
    id: id,
    name: 'Testol',
    strength: '1 mg',
    repeat: repeat,
    times: times,
    weekdays: weekdays,
    intervalDays: intervalDays,
    stock: stock,
    quantity: quantity,
    startDate: start ?? DateTime(2026, 6),
    endDate: end,
    pausedFrom: pausedFrom,
    minHoursBetween: minHours,
    maxPerDay: max,
  );

  DoseLog log(
    DateTime day,
    int minutes, {
    DoseStatus status = DoseStatus.taken,
    DateTime? at,
    String note = '',
  }) => DoseLog(
    id: '$day$minutes',
    medicationId: 'm',
    day: day.dateOnly,
    minutes: minutes,
    status: status,
    at: at ?? DateTime(day.year, day.month, day.day, 0, minutes),
    quantity: 1,
    note: note,
  );

  DoseBook book(Medication m, [List<DoseLog> logs = const []]) =>
      DoseBook(medications: [m], logs: logs, now: now);

  group('schedule', () {
    test('respects weekdays, intervals, course end and pause', () {
      final weekly = med(repeat: Repeat.weekdays, weekdays: [1, 4]);
      expect(weekly.occursOn(DateTime(2026, 6, 15)), isTrue);
      expect(weekly.occursOn(DateTime(2026, 6, 16)), isFalse);
      final interval = med(repeat: Repeat.interval);
      expect(interval.occursOn(DateTime(2026, 6, 4)), isTrue);
      expect(interval.occursOn(DateTime(2026, 6, 5)), isFalse);
      final course = med(end: DateTime(2026, 6, 10));
      expect(course.occursOn(DateTime(2026, 6, 10, 23)), isTrue);
      expect(course.occursOn(DateTime(2026, 6, 11)), isFalse);
      final paused = med(pausedFrom: DateTime(2026, 6, 12));
      expect(paused.occursOn(DateTime(2026, 6, 11)), isTrue);
      expect(paused.occursOn(DateTime(2026, 6, 12)), isFalse);
      expect(med().occursOn(DateTime(2026, 5, 31)), isFalse);
    });

    test('states follow the clock and grace period', () {
      final doses = book(med(times: [480, 570, 1200])).forDay(now);
      expect(doses.map((d) => d.state), [
        DoseState.late,
        DoseState.due,
        DoseState.upcoming,
      ]);
      expect(
        book(med()).forDay(DateTime(2026, 6, 14)).first.state,
        DoseState.missed,
      );
    });

    test('editing times does not turn past doses into missed ones', () {
      final yesterday = DateTime(2026, 6, 14);
      final doses = book(med(times: [540, 1200]), [
        log(yesterday, 480),
        log(yesterday, 1200),
      ]).forDay(yesterday);
      expect(doses.map((d) => d.minutes), [480, 1200]);
      expect(doses.every((d) => d.state == DoseState.taken), isTrue);
    });
  });

  group('adherence', () {
    test('counts missed doses and ignores what is still ahead', () {
      final logs = [
        log(DateTime(2026, 6, 14), 480),
        log(DateTime(2026, 6, 14), 1200, status: DoseStatus.skipped),
        log(now, 480),
      ];
      final b = book(med(start: DateTime(2026, 6, 13)), logs);
      expect(b.adherence(end: now, days: 3), 2 / 5);
      expect(
        book(med(repeat: Repeat.asNeeded)).adherence(end: now, days: 7),
        isNull,
      );
    });

    test('late doses lower the on-time share only', () {
      final day = DateTime(2026, 6, 14);
      final b = book(med(), [
        log(day, 480, at: DateTime(2026, 6, 14, 11)),
        log(day, 1200),
      ]);
      expect(b.onTimeShare(end: day, days: 1), 0.5);
    });

    test('an unfinished today keeps the streak, a gap ends it', () {
      final logs = [
        for (final day in [12, 13, 14]) ...[
          log(DateTime(2026, 6, day), 480),
          log(DateTime(2026, 6, day), 1200),
        ],
      ];
      expect(book(med(), logs).streak, 3);
      expect(book(med(), logs.skip(1).toList()).streak, 2);
    });
  });

  group('stock', () {
    test('run-out date skips doses already recorded today', () {
      expect(book(med(stock: 4)).daysLeft(med(stock: 4)), 2);
      expect(book(med(stock: 4), [log(now, 480)]).daysLeft(med(stock: 4)), 2);
      expect(book(med(stock: 3), [log(now, 480)]).daysLeft(med(stock: 3)), 2);
      expect(book(med(stock: 1)).daysLeft(med(stock: 1)), 0);
    });

    test('a course that ends before the stock never runs out', () {
      final m = med(stock: 10, end: DateTime(2026, 6, 16));
      expect(book(m).runOutDate(m), isNull);
      expect(med().withStock(-2).stock, 0);
    });
  });

  group('as needed', () {
    final prn = med(repeat: Repeat.asNeeded, minHours: 6, max: 2);

    test('uses the later of the two limits the user entered', () {
      final logs = [log(now, 60), log(now, 540)];
      final status = asNeededStatus(prn, logs, now);
      expect(status.lastDay, 2);
      expect(status.isLimitReached, isTrue);
      expect(status.nextAt, DateTime(2026, 6, 16, 1));
    });

    test('has no limit when none was entered', () {
      final free = med(repeat: Repeat.asNeeded);
      expect(asNeededStatus(free, [log(now, 590)], now).nextAt, isNull);
      expect(
        asNeededStatus(prn, [log(now, 540)], now).nextAt,
        DateTime(2026, 6, 15, 15),
      );
    });
  });

  test('alerts cover late doses, low stock and near visits', () {
    final alerts = buildAlerts(
      book: DoseBook(
        medications: [med(stock: 3, start: now.dateOnly)],
        logs: const [],
        now: now,
      ),
      visits: [
        Visit(
          id: 'v',
          personId: 'me',
          contactId: 'c',
          at: DateTime(2026, 6, 17, 9),
          purpose: 'Check',
        ),
        Visit(
          id: 'far',
          personId: 'me',
          contactId: 'c',
          at: DateTime(2026, 6, 25, 9),
          purpose: 'Later',
        ),
      ],
      people: const [],
      refillDays: 7,
    );
    expect(alerts.map((a) => a.kind).toSet(), {
      AlertKind.late,
      AlertKind.refill,
      AlertKind.visit,
    });
    expect(alerts.where((a) => a.kind == AlertKind.visit), hasLength(1));
  });

  test('summary lists adherence and reasons', () {
    final text = buildReport(
      personName: 'Sam',
      book: book(med(start: DateTime(2026, 6, 14)), [
        log(DateTime(2026, 6, 14), 480),
        log(
          DateTime(2026, 6, 14),
          1200,
          status: DoseStatus.skipped,
          note: 'Travelling',
        ),
        log(now, 480),
      ]),
      measurements: const [],
      personId: 'me',
      days: 7,
    );
    expect(text, contains('67% of planned doses taken'));
    expect(text, contains('14 Jun Testol: Travelling'));
    expect(text, isNot(contains('MEASUREMENTS')));
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'medimate',
    seed: mockSeed,
    app: (s) => MediMateApp(services: s),
  );

  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('taking a dose lowers the stock and undo restores it', (
    tester,
  ) async {
    await launch(tester);
    final cubit = tester
        .element(find.byType(AppShell))
        .read<CollectionCubit<Medication>>();
    await tester.tap(find.byTooltip('Take Thyrolin'));
    await settle(tester);
    expect(cubit.byId('thyrolin')!.stock, 11);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(cubit.byId('thyrolin')!.stock, 12);
    await shutDown(tester);
  });

  testWidgets('switching person changes the cabinet', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Alex'));
    await settle(tester);
    await tester.tap(find.text('George'));
    await settle(tester);
    await tester.tap(find.text('Cabinet'));
    await settle(tester);
    expect(find.text("George's cabinet"), findsOneWidget);
    expect(find.textContaining('Amlodex'), findsWidgets);
    expect(find.textContaining('Thyrolin'), findsNothing);
    await shutDown(tester);
  });

  testWidgets('a refill raises the stock and is listed', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Cabinet'));
    await settle(tester);
    await tester.tap(find.text('Refill').first);
    await settle(tester);
    await tester.tap(find.text('Add to stock'));
    await settle(tester);
    final context = tester.element(find.byType(AppShell));
    expect(
      context.read<CollectionCubit<Medication>>().byId('omelia')!.stock,
      32,
    );
    expect(context.read<CollectionCubit<Refill>>().items, hasLength(9));
    await shutDown(tester);
  });
}
