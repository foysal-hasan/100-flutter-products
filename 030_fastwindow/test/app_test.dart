import 'package:fastwindow/app.dart';
import 'package:fastwindow/data/mock_seed.dart';
import 'package:fastwindow/domain/challenge.dart';
import 'package:fastwindow/domain/fast.dart';
import 'package:fastwindow/domain/fast_stats.dart';
import 'package:fastwindow/domain/intake.dart';
import 'package:fastwindow/domain/schedule.dart';
import 'package:fastwindow/domain/updates.dart';

import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'fastwindow',
    seed: mockSeed,
    app: (s) => FastWindowApp(services: s),
  );

  /// A fast that ended on [day] of May 2026 at noon.
  Fast fast(int day, double hours, {Feeling? feeling, String note = ''}) {
    final end = DateTime(2026, 5, day, 12);
    return Fast(
      id: '$day',
      goalHours: 16,
      start: end.subtract(Duration(minutes: (hours * 60).round())),
      end: end,
      feeling: feeling,
      note: note,
    );
  }

  test('progress and goal follow elapsed time', () {
    final active = Fast(id: 'a', goalHours: 16, start: DateTime(2026, 5, 1, 8));
    expect(active.progress(DateTime(2026, 5, 1, 16)), 0.5);
    expect(active.reachedGoal(DateTime(2026, 5, 2)), isTrue);
    expect(active.elapsed(DateTime(2026, 5)), Duration.zero);
    expect(formatHours(const Duration(hours: 16, minutes: 5)), '16h 05m');
  });

  group('fast validation', () {
    final now = DateTime(2026, 5, 10, 12);
    String? check(DateTime start, DateTime? end, {String? exceptId}) =>
        fastProblem(
          start: start,
          end: end,
          fasts: [fast(9, 16)],
          now: now,
          exceptId: exceptId,
        );

    test('rejects the future, reversed and endless ranges', () {
      expect(check(DateTime(2026, 5, 11), null), contains('future'));
      expect(
        check(DateTime(2026, 5, 7, 12), DateTime(2026, 5, 7, 10)),
        contains('after the start'),
      );
      expect(
        check(DateTime(2026, 5, 4), DateTime(2026, 5, 7)),
        contains('48 hours'),
      );
    });

    test('rejects overlap but lets fasts touch', () {
      expect(
        check(DateTime(2026, 5, 9, 11), DateTime(2026, 5, 9, 20)),
        contains('overlaps'),
      );
      expect(check(DateTime(2026, 5, 9, 12), null), isNull);
      expect(
        check(
          DateTime(2026, 5, 8, 22),
          DateTime(2026, 5, 9, 11),
          exceptId: '9',
        ),
        isNull,
      );
    });
  });

  group('schedule', () {
    List<DayPlan> week({int hours = 16, Set<int> rest = const {}}) => [
      for (var day = 1; day <= 7; day++)
        DayPlan(
          weekday: day,
          fastHours: hours,
          startMinutes: 1200,
          isRest: rest.contains(day),
        ),
    ];

    // 4 May 2026 is a Monday.
    test('next planned fast skips rest days', () {
      final next = nextPlanned(week(rest: {1, 2}), DateTime(2026, 5, 4, 12));
      expect(next?.start, DateTime(2026, 5, 6, 20));
      expect(
        nextPlanned(week(rest: {1, 2, 3, 4, 5, 6, 7}), DateTime(2026)),
        isNull,
      );
    });

    test('a planned fast is current past midnight until its end', () {
      expect(
        currentPlanned(week(), DateTime(2026, 5, 5, 11, 59))?.start,
        DateTime(2026, 5, 4, 20),
      );
      expect(currentPlanned(week(), DateTime(2026, 5, 5, 12)), isNull);
    });

    test('conflicts appear when a fast runs into the next', () {
      final plans = [
        const DayPlan(weekday: 7, fastHours: 20, startMinutes: 1320),
        const DayPlan(weekday: 1, fastHours: 12, startMinutes: 1000),
      ];
      expect(scheduleConflicts(plans), {7});
      expect(scheduleConflicts(week(hours: 20)), isEmpty);
    });

    test('rest days keep the streak, other gaps end it', () {
      final fasts = [fast(4, 16), fast(5, 17), fast(7, 16)];
      final now = DateTime(2026, 5, 8, 9);
      expect(goalStreak(fasts, now), 1);
      // The fast missing on Wednesday would have started on Tuesday.
      expect(goalStreak(fasts, now, week(rest: {2})), 3);
      expect(goalStreak([fast(4, 10)], now), 0);
    });
  });

  group('statistics', () {
    test('averages and rates', () {
      final fasts = [fast(4, 17), fast(3, 16), fast(2, 11)];
      expect(averageHours(fasts), closeTo(44 / 3, 0.01));
      expect(goalRate(fasts), closeTo(2 / 3, 1e-9));
      expect(averageHours(const []), isNull);
    });

    test('usual start averages across midnight', () {
      Fast at(int hour, int minute) => Fast(
        id: '$hour',
        goalHours: 12,
        start: DateTime(2026, 5, 4, hour, minute),
        end: DateTime(2026, 5, 6),
      );
      final usual = usualStart([at(23, 40), at(0, 20)])!;
      expect(usual.minutes, 0);
      expect(usual.spread, 20);
    });

    test('eating window ignores gaps of a day or more', () {
      expect(
        averageWindow([fast(4, 16), fast(5, 16), fast(8, 16)]),
        const Duration(hours: 8),
      );
      expect(averageWindow([fast(4, 16)]), isNull);
    });

    test('filters and csv', () {
      final fasts = [fast(4, 17), fast(3, 10, note: '=1+1'), fast(2, 18)];
      expect(filterFasts(fasts, result: FastResult.reached).map((f) => f.id), [
        '4',
        '2',
      ]);
      expect(filterFasts(fasts, longestFirst: true).first.id, '2');
      expect(filterFasts(fasts, onlyNotes: true).single.id, '3');
      expect(fastsToCsv(fasts), contains("'=1+1"));
    });
  });

  group('intake', () {
    test('fasting spans are cut at midnight', () {
      final spans = fastingSpans(DateTime(2026, 5, 5), [
        fast(5, 16),
        fast(6, 16),
      ], DateTime(2026, 5, 7));
      expect(spans, [(0, 720), (1200, 1440)]);
    });

    test('a meal at the end of a fast is not inside it', () {
      Meal meal(int hour) => Meal(
        id: 'm',
        at: DateTime(2026, 5, 5, hour),
        kind: MealKind.meal,
        title: 'x',
      );
      final fasts = [fast(5, 16)];
      final now = DateTime(2026, 5, 6);
      expect(isInsideFast(meal(9), fasts, now), isTrue);
      expect(isInsideFast(meal(12), fasts, now), isFalse);
    });

    test('ounces are rounded for display only', () {
      expect(WaterUnit.oz.format(250), '8 oz');
      expect(WaterUnit.ml.format(1250), '1,250 ml');
    });
  });

  group('challenges', () {
    Challenge challenge(ChallengeKind kind, int target) => Challenge(
      id: 'c',
      kind: kind,
      title: 'C',
      target: target,
      from: DateTime(2026, 5, 3),
      to: DateTime(2026, 5, 5),
    );
    List<DateTime> hits(Challenge c, {List<Drink> drinks = const []}) =>
        challengeHits(
          c,
          fasts: [fast(2, 16), fast(3, 16), fast(4, 10), fast(5, 16)],
          drinks: drinks,
          meals: const [],
          waterGoal: 1000,
        );

    test('count reached fasts inside the dates, last day included', () {
      expect(hits(challenge(ChallengeKind.fasts, 2)), hasLength(2));
    });

    test('water days need the goal', () {
      final drinks = [
        Drink(id: '1', at: DateTime(2026, 5, 3, 9), ml: 600),
        Drink(id: '2', at: DateTime(2026, 5, 3, 15), ml: 400),
        Drink(id: '3', at: DateTime(2026, 5, 4, 9), ml: 900),
      ];
      expect(hits(challenge(ChallengeKind.waterDays, 1), drinks: drinks), [
        DateTime(2026, 5, 3),
      ]);
    });

    test('status follows progress first, then the date', () {
      final c = challenge(ChallengeKind.fasts, 2);
      expect(
        challengeStatus(c, 1, DateTime(2026, 5, 5, 23)),
        ChallengeStatus.running,
      );
      expect(challengeStatus(c, 1, DateTime(2026, 5, 6)), ChallengeStatus.over);
      expect(challengeStatus(c, 2, DateTime(2026, 5, 6)), ChallengeStatus.done);
    });
  });

  test('a forgotten timer is mentioned after 24 hours', () {
    List<UpdateKind> kinds(int hours) {
      final now = DateTime(2026, 5, 10, 12);
      return buildUpdates(
        fasts: [
          Fast(
            id: 'a',
            goalHours: 16,
            start: now.subtract(Duration(hours: hours)),
          ),
        ],
        schedule: const [],
        drinks: const [],
        meals: const [],
        challenges: const [],
        waterGoal: 2000,
        now: now,
      ).map((u) => u.kind).toList();
    }

    expect(kinds(10), isEmpty);
    expect(kinds(17), [UpdateKind.goal]);
    expect(kinds(25), [UpdateKind.longFast]);
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'fastwindow',
      seed: mockSeed,
      app: (s) => FastWindowApp(services: s),
    );
  }

  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('ends a fast, confirms safety once and starts another', (
    tester,
  ) async {
    await launch(tester);
    await tester.open(find.text('End fast early'));
    await tester.open(find.text('Finish'));
    await tester.open(find.byType(BackButton));
    await tester.open(find.textContaining(RegExp(r'^Start \d+ hour fast')));
    expect(find.text('Before your first fast'), findsOneWidget);
    await tester.open(find.text('All of this applies to me'));
    await tester.open(find.text('Continue'));
    expect(find.text('Just getting started'), findsOneWidget);
    final fasts = tester
        .element(find.text('Just getting started'))
        .read<CollectionCubit<Fast>>()
        .items;
    expect(fasts.where((f) => f.isActive), hasLength(1));
    await shutDown(tester);
  });

  testWidgets('water can be added and taken back', (tester) async {
    await launch(tester);
    final drinks = tester
        .element(find.byType(AppShell))
        .read<CollectionCubit<Drink>>();
    final before = waterOn(DateTime.now(), drinks.items);
    await tester.open(find.text('+500 ml'));
    expect(waterOn(DateTime.now(), drinks.items), before + 500);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(waterOn(DateTime.now(), drinks.items), before);
    await shutDown(tester);
  });
}
