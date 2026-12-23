import 'package:sleepwell/app.dart';
import 'package:sleepwell/data/mock_seed.dart';
import 'package:sleepwell/domain/analysis.dart';
import 'package:sleepwell/domain/night.dart';
import 'package:sleepwell/domain/schedule.dart';

import 'support/test_app.dart';

/// Night ending on 10 May + [day] offset at 07:00 after [minutes] in bed.
Night _night(
  int day, {
  int minutes = 480,
  int latency = 0,
  int awake = 0,
  int quality = 5,
  List<Factor> factors = const [],
}) {
  final wake = DateTime(2026, 5, day, 7);
  return Night(
    id: '$day',
    bedtime: wake.subtract(Duration(minutes: minutes)),
    wakeTime: wake,
    quality: quality,
    latency: latency,
    awakenings: awake > 0 ? 1 : 0,
    awakeMinutes: awake,
    factors: factors,
  );
}

Future<void> _pump(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'sleepwell',
  seed: mockSeed,
  app: (s) => SleepwellApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'sleepwell',
    seed: mockSeed,
    app: (s) => SleepwellApp(services: s),
  );

  group('night', () {
    test('bedtime after wake time belongs to the previous day', () {
      final (bed, wake) = resolveNight(
        DateTime(2026, 5, 10),
        bedMinutes: 1380,
        wakeMinutes: 420,
      );
      expect(bed, DateTime(2026, 5, 9, 23));
      expect(wake, DateTime(2026, 5, 10, 7));
    });

    test('eight good hours score 100', () {
      final night = _night(10);
      expect(night.score, 100);
      expect(night.stages.length, 32);
    });

    test('time awake lowers sleep, efficiency and score', () {
      final night = _night(10, latency: 30, awake: 66);
      expect(night.asleep.inMinutes, 384);
      expect(night.efficiency, 0.8);
      expect(night.score, lessThan(_night(10).score));
      expect(night.scoreFor(6.4), greaterThan(night.score));
    });

    test('rejects overlaps, impossible and future nights', () {
      String? problem(Night night, {List<Nap> naps = const []}) => nightProblem(
        night,
        nights: [_night(9)],
        naps: naps,
        now: DateTime(2026, 5, 10, 12),
      );
      expect(problem(_night(10)), isNull);
      expect(problem(_night(9)), isNull, reason: 'editing the same night');
      expect(problem(_night(11)), contains('not woken up'));
      expect(problem(_night(10, minutes: 17 * 60)), contains('16 hours'));
      expect(problem(_night(10, latency: 480)), contains('no time asleep'));
      expect(
        problem(
          _night(10),
          naps: [
            Nap(id: 'n', start: DateTime(2026, 5, 9, 22, 50), minutes: 20),
          ],
        ),
        contains('nap'),
      );
    });

    test('naps warn when late or long', () {
      Nap nap(int hour, int minutes) =>
          Nap(id: 'n', start: DateTime(2026, 5, 10, hour), minutes: minutes);
      expect(nap(13, 20).warning, isNull);
      expect(nap(13, 60).warning, contains('groggy'));
      expect(nap(17, 20).warning, contains('bedtime'));
    });
  });

  group('schedule', () {
    test('calculator wraps around midnight', () {
      expect(bedtimesFor(420).first, (6, 1305));
      expect(wakeTimesFor(1380).first, (6, 495));
    });

    Tonight at(DateTime now, {int debt = 0}) => planTonight(
      const SleepPlan(),
      now,
      debtMinutes: debt,
      routineMinutes: 40,
    );

    test('plans the next wake-up, also after midnight', () {
      // 11 May 2026 is a Monday.
      final evening = at(DateTime(2026, 5, 11, 20));
      expect(evening.wake, DateTime(2026, 5, 12, 7));
      expect(evening.bedtime, DateTime(2026, 5, 11, 22, 45));
      expect(evening.windDown, DateTime(2026, 5, 11, 22, 5));
      final late = at(DateTime(2026, 5, 12, 1));
      expect(late.wake, DateTime(2026, 5, 12, 7));
      expect(late.isLate(DateTime(2026, 5, 12, 1)), isTrue);
      expect(late.stillPossible(DateTime(2026, 5, 12, 1)).inMinutes, 345);
    });

    test('free days use their own wake time', () {
      expect(at(DateTime(2026, 5, 15, 20)).wake.hour, 8);
    });

    test('debt is repaid in small portions', () {
      expect(at(DateTime(2026, 5, 11, 20), debt: 80).extraMinutes, 20);
      expect(at(DateTime(2026, 5, 11, 20), debt: 900).extraMinutes, 45);
    });

    test('a session becomes a nap or a night by length', () {
      final start = DateTime(2026, 5, 10, 13);
      SessionKind after(int minutes) =>
          SessionKind.of(start, start.add(Duration(minutes: minutes)));
      expect(after(5), SessionKind.none);
      expect(after(30), SessionKind.nap);
      expect(after(180), SessionKind.night);
    });
  });

  group('analysis', () {
    final now = DateTime(2026, 5, 10, 12);

    test('debt never drops below zero and naps pay it back', () {
      final nights = [
        _night(8, minutes: 600),
        _night(9, minutes: 420),
        _night(10, minutes: 420),
      ];
      expect(sleepDebt(nights, const [], 480, now), 120);
      final nap = Nap(id: 'n', start: DateTime(2026, 5, 9, 14), minutes: 30);
      expect(sleepDebt(nights, [nap], 480, now), 90);
    });

    test('factors need three nights on both sides', () {
      final nights = [
        for (var day = 1; day <= 3; day++) _night(day),
        for (var day = 4; day <= 6; day++)
          _night(day, quality: 2, factors: const [Factor.caffeine]),
        _night(7, factors: const [Factor.bath]),
      ];
      final effects = factorEffects(nights, 8);
      expect(effects.single.factor, Factor.caffeine);
      expect(effects.single.points, -18);
    });

    test('week report only counts wake-ups from Monday to Sunday', () {
      final report = WeekReport(
        [_night(3), _night(4), _night(10), _night(11)],
        DateTime(2026, 5, 6),
        8,
      );
      expect(report.start, DateTime(2026, 5, 4));
      expect(report.nights.map((n) => n.id), ['4', '10']);
      expect(report.onGoal, 2);
    });

    test('social jetlag compares the middle of sleep', () {
      final nights = [
        _night(7),
        _night(8),
        for (final day in [9, 10])
          Night(
            id: 'f$day',
            bedtime: DateTime(2026, 5, day, 0, 30),
            wakeTime: DateTime(2026, 5, day, 8, 30),
            quality: 4,
          ),
      ];
      expect(socialJetlag(nights, const SleepPlan()), 90);
      expect(socialJetlag(nights.take(2).toList(), const SleepPlan()), isNull);
    });
  });

  testWidgets('a night can be edited from the diary', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Diary'));
    await settle(tester);
    await tester.open(find.text('Coffee at five was a mistake.'));
    await tester.tap(find.byTooltip('Edit night'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Save night'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'Switched to decaf.');
    await tester.open(find.text('Save night'));
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(
      find.text('Switched to decaf.', skipOffstage: false),
      findsOneWidget,
    );
    await _close(tester);
  });

  testWidgets('deleting a night can be undone', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Diary'));
    await settle(tester);
    await tester.open(find.text('Coffee at five was a mistake.'));
    await tester.tap(find.byTooltip('Delete night'));
    await settle(tester);
    expect(find.text('Coffee at five was a mistake.'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(
      find.text('Coffee at five was a mistake.', skipOffstage: false),
      findsOneWidget,
    );
    await _close(tester);
  });

  testWidgets('sleep mode stays on until you say you are awake', (
    tester,
  ) async {
    await _pump(tester);
    await tester.open(find.text('Go to bed'));
    expect(find.textContaining('In bed since'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, 900));
    await settle(tester);
    expect(find.text('Sleep mode is on'), findsOneWidget);
    await tester.open(find.text('Sleep mode is on'));
    await tester.tap(find.text("I'm awake"));
    await settle(tester);
    await tester.tap(find.text('Stop'));
    await settle(tester);
    expect(find.text('Go to bed'), findsOneWidget);
    await _close(tester);
  });
}
