import 'package:habitloop/app.dart';
import 'package:habitloop/data/mock_seed.dart';
import 'package:habitloop/domain/challenge.dart';
import 'package:habitloop/domain/habit.dart';
import 'package:habitloop/domain/insights.dart';
import 'package:habitloop/domain/nudges.dart';
import 'package:habitloop/domain/schedule.dart';
import 'package:habitloop/domain/streaks.dart';
import 'package:habitloop/domain/strength.dart';
import 'package:habitloop/presentation/cubits/loop_prefs_cubit.dart';

import 'support/test_app.dart';

/// A Monday.
final _today = DateTime(2026, 6, 8);

DateTime _ago(int days) => addDays(_today, -days);

Habit _habit({
  String id = 'h',
  Schedule schedule = Schedule.daily,
  HabitKind kind = HabitKind.check,
  int target = 1,
  Map<int, int> log = const {},
  Set<int> skips = const {},
  int age = 60,
}) => Habit(
  id: id,
  name: id,
  icon: HabitIcon.run,
  color: 0,
  schedule: schedule,
  kind: kind,
  target: target,
  createdAt: _ago(age),
  log: {for (final e in log.entries) _ago(e.key): e.value},
  skips: {for (final d in skips) _ago(d)},
);

Map<int, int> _done(Iterable<int> daysAgo) => {for (final d in daysAgo) d: 1};

void main() {
  smokeTest(
    name: 'habitloop',
    seed: mockSeed,
    app: (s) => HabitloopApp(services: s),
  );

  group('streaks', () {
    int current(Habit h, [List<Pause> pauses = const []]) =>
        currentStreak(h, _today, pauses).length;

    test('an open today does not break the streak', () {
      expect(current(_habit(log: _done([1, 2, 4]))), 2);
      expect(current(_habit(log: _done([0, 1, 2, 4]))), 3);
    });

    test('unscheduled days are passed over', () {
      const weekdays = Schedule.weekdays({1, 2, 3, 4, 5});
      final habit = _habit(schedule: weekdays, log: _done([0, 3, 4]));
      expect(current(habit), 3);
      expect(bestStreak(habit, _today, const []).length, 3);
    });

    test('excused days and breaks keep the streak without adding to it', () {
      expect(current(_habit(log: _done([1, 3]), skips: {2})), 2);
      final pause = Pause(id: 'p', start: _ago(5), end: _ago(2), reason: '');
      expect(current(_habit(log: _done([1, 6, 7])), [pause]), 3);
    });

    test('weekly quotas count weeks and leave the running one open', () {
      // Weeks before this Monday: days 1-7, 8-14 and 15-21 ago.
      final habit = _habit(
        schedule: const Schedule.perWeek(2),
        log: _done([2, 5, 9, 12, 16]),
        age: 21,
      );
      final streak = currentStreak(habit, _today, const []);
      expect(streak, const Streak(2, inWeeks: true));
      expect(streak.label, '2 weeks');
    });

    test('intervals count from the first day', () {
      final habit = _habit(
        schedule: const Schedule.interval(3),
        log: _done([0, 3, 6]),
        age: 9,
      );
      expect(habit.isDue(_ago(3)), isTrue);
      expect(habit.isDue(_ago(2)), isFalse);
      expect(current(habit), 3);
      expect(currentStreak(habit, _today, const []).phrase, '3 times in a row');
    });
  });

  group('habits', () {
    test('amounts are done at the target, limits until it is passed', () {
      final amount = _habit(kind: HabitKind.amount, target: 8, log: {0: 6});
      expect(amount.isDone(_today), isFalse);
      expect(amount.progressOn(_today), 0.75);
      expect(amount.logged(_today, 8).isDone(_today), isTrue);
      final limit = _habit(kind: HabitKind.limit, target: 2, log: {0: 2, 1: 3});
      expect(limit.isDone(_today), isTrue);
      expect(limit.isDone(_ago(1)), isFalse);
      expect(limit.statusOn(_ago(2), _today, const []), DayStatus.done);
    });

    test('the quick action ticks, counts and starts over', () {
      final check = _habit().advanced(_today);
      expect(check.isDone(_today), isTrue);
      expect(check.advanced(_today).log, isEmpty);
      final amount = _habit(kind: HabitKind.amount, target: 2, log: {0: 1});
      expect(amount.advanced(_today).amountOn(_today), 2);
      expect(amount.advanced(_today).advanced(_today).amountOn(_today), 0);
    });

    test('logging a day removes its excuse', () {
      final habit = _habit(skips: {0});
      expect(habit.statusOn(_today, _today, const []), DayStatus.skipped);
      expect(habit.logged(_today, 1).skips, isEmpty);
    });

    test('nothing is due before the habit existed', () {
      expect(_habit(age: 3).isDue(_ago(4)), isFalse);
      expect(_habit(age: 3).isDue(_ago(3)), isTrue);
    });

    test('the day is judged without excused and waiting habits', () {
      final habits = [
        _habit(id: 'a', log: _done([0])),
        _habit(id: 'b'),
        _habit(id: 'c', skips: {0}),
        _habit(id: 'd', schedule: const Schedule.perWeek(2)),
        _habit(id: 'e', schedule: const Schedule.perWeek(7)),
      ];
      expect(tally(habits, _today, _today, const []), (done: 1, due: 3));
    });

    test('strength grows, forgives a miss and ignores excused days', () {
      double strength(Habit h) => strengthSeries(h, _today, const []).last;
      final steady = strength(
        _habit(log: _done([for (var i = 0; i < 60; i++) i])),
      );
      final oneMiss = strength(
        _habit(
          log: _done([
            for (var i = 0; i < 60; i++)
              if (i != 10) i,
          ]),
        ),
      );
      final excused = strength(
        _habit(
          log: _done([
            for (var i = 0; i < 60; i++)
              if (i != 10) i,
          ]),
          skips: {10},
        ),
      );
      expect(steady, greaterThan(0.9));
      expect(oneMiss, inExclusiveRange(steady - 0.1, steady));
      expect(excused, closeTo(steady, 0.01));
      expect(strength(_habit()), 0);
    });

    test('schedules describe themselves', () {
      expect(Schedule.daily.label, 'Every day');
      expect(const Schedule.weekdays({7, 6}).label, 'Weekends');
      expect(const Schedule.weekdays({3, 1}).label, 'Mon, Wed');
      expect(const Schedule.interval(2).label, 'Every other day');
      expect(const Schedule.perWeek(1).label, 'Once a week');
    });
  });

  group('challenges', () {
    ChallengeStatus status(Habit habit, {int start = 9, int goal = 8}) =>
        ChallengeStatus.of(
          Challenge(
            id: 'c',
            habitId: 'h',
            title: '',
            start: _ago(start),
            days: 10,
            goal: goal,
          ),
          habit,
          _today,
        );

    test('is active while the goal can still be reached', () {
      final s = status(_habit(log: _done([1, 2, 3, 4, 5, 6, 7])));
      expect(s.state, ChallengeState.active);
      expect(s.chances, 1);
      expect(s.spare, 0);
    });

    test('is lost as soon as it cannot be won, and won early', () {
      expect(status(_habit(log: _done([1, 2]))).state, ChallengeState.lost);
      expect(
        status(_habit(log: _done([0, 1, 2])), goal: 3).state,
        ChallengeState.won,
      );
      expect(status(_habit(), start: -2).state, ChallengeState.upcoming);
    });

    test('only scheduled days are possible', () {
      final habit = _habit(schedule: const Schedule.weekdays({1, 3}));
      expect(possibleDays(habit, _today, 14), 4);
    });
  });

  group('insights', () {
    CheckIn mood(int daysAgo, int value) =>
        CheckIn(day: _ago(daysAgo), mood: value);

    test('mood links need five days on both sides', () {
      final habit = _habit(log: _done([1, 2, 3, 4, 5]));
      final checkIns = [for (var i = 1; i <= 10; i++) mood(i, i <= 5 ? 5 : 3)];
      expect(moodLinks([habit], checkIns).single.difference, 2);
      expect(moodLinks([habit], checkIns.take(9)), isEmpty);
    });

    test('the weekly review compares with the week before', () {
      final habit = _habit(log: _done([1, 2, 3, 4, 5, 6, 7, 8, 9]));
      final review = WeekReview.of(
        [habit],
        [mood(1, 4), mood(2, 2), mood(9, 1)],
        weekOf(_ago(1)),
        _today,
        const [],
      );
      expect(review.rate, 1);
      expect(review.previousRate, closeTo(2 / 7, 0.001));
      expect(review.perfectDays, 7);
      expect(review.mood, 3);
      expect(review.rows.single.$3, 7);
    });
  });

  test('nudges name what is urgent today', () {
    final nudges = buildNudges(
      habits: [
        _habit(id: 'risk', log: _done([1, 2, 3])),
        _habit(id: 'six', log: _done([1, 2, 3, 4, 5, 6])),
        _habit(id: 'done', log: _done([0, 1, 2, 3])),
        _habit(id: 'week', schedule: const Schedule.perWeek(7)),
      ],
      challenges: const [],
      checkIns: const [],
      pauses: const [],
      now: DateTime(2026, 6, 8, 20),
      today: _today,
    );
    expect(nudges.map((n) => (n.kind, n.habitId)), [
      (NudgeKind.atRisk, 'risk'),
      (NudgeKind.quota, 'week'),
      (NudgeKind.milestone, 'six'),
      (NudgeKind.checkIn, null),
    ]);
  });

  test('the day can start after midnight', () {
    const prefs = LoopPrefs(dayStartHour: 3);
    expect(prefs.todayAt(DateTime(2026, 6, 8, 2, 59)), DateTime(2026, 6, 7));
    expect(prefs.todayAt(DateTime(2026, 6, 8, 3)), DateTime(2026, 6, 8));
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(840, 2400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'habitloop',
      seed: mockSeed,
      app: (s) => HabitloopApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('counts up an amount and completes it', (tester) async {
    await launch(tester);
    await tester.open(find.byTooltip('Add one to Drink water'));
    expect(find.text('6 of 8 glasses'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.open(find.byTooltip('Add one to Drink water'));
    }
    expect(find.byTooltip('Undo Drink water'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a routine walks through the open evening habits', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Start routine').last);
    await settle(tester);
    expect(find.text('Evening routine'), findsOneWidget);
    await tester.tap(find.textContaining('All 20'));
    await settle(tester);
    expect(find.text('In bed by eleven'), findsOneWidget);
    while (find.text('Later').evaluate().isNotEmpty) {
      await tester.tap(find.text('Later'));
      await settle(tester);
    }
    expect(find.textContaining('1 of '), findsOneWidget);
    await close(tester);
  });

  testWidgets('adds a habit from the library', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Habits'));
    await settle(tester);
    await tester.tap(find.text('New habit'));
    await settle(tester);
    await tester.tap(find.text('Strength training'));
    await settle(tester);
    await tester.tap(find.text('Save habit'));
    await settle(tester);
    expect(find.text('Strength training'), findsWidgets);
    expect(find.text('Just started'), findsOneWidget);
    await close(tester);
  });
}
