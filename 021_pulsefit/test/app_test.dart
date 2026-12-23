import 'package:pulsefit/app.dart';
import 'package:pulsefit/data/mock_seed.dart';
import 'package:pulsefit/domain/body.dart';
import 'package:pulsefit/domain/coach.dart';
import 'package:pulsefit/domain/movement.dart';
import 'package:pulsefit/domain/plan.dart';
import 'package:pulsefit/domain/units.dart';
import 'package:pulsefit/domain/weekly_stats.dart';
import 'package:pulsefit/domain/workout.dart';
import 'package:pulsefit/presentation/cubits/session_cubit.dart';

import 'support/test_app.dart';

WorkoutLog _log(
  DateTime date,
  double weight, {
  List<int> reps = const [5],
  String exercise = 'Squat',
  bool warmUp = false,
}) => WorkoutLog(
  id: '$date$weight',
  title: 'Test',
  date: date,
  seconds: 1800,
  programId: 'p',
  sets: [
    for (final r in reps)
      SetLog(exercise: exercise, weight: weight, reps: r, warmUp: warmUp),
  ],
);

const _squat = Exercise(
  name: 'Squat',
  muscle: 'Legs',
  sets: 3,
  reps: 5,
  weight: 60,
  restSeconds: 90,
);

const _program = Program(
  id: 'p',
  title: 'Test',
  level: 'Beginner',
  focus: 'Strength',
  color: 0xFF000000,
  exercises: [
    _squat,
    Exercise(
      name: 'Row',
      muscle: 'Back',
      sets: 1,
      reps: 8,
      weight: 40,
      restSeconds: 60,
    ),
  ],
);

Future<void> _pump(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'pulsefit',
  seed: mockSeed,
  app: (s) => PulsefitApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'pulsefit',
    seed: mockSeed,
    app: (s) => PulsefitApp(services: s),
  );

  final wednesday = DateTime(2026, 12, 23);

  group('weekly stats', () {
    test('only include the current Monday-based week', () {
      final stats = WeeklyStats([
        _log(DateTime(2026, 12, 21), 100),
        _log(DateTime(2026, 12, 20), 80),
      ], wednesday);
      expect(stats.workouts, 1);
      expect(stats.minutes, 30);
      expect(stats.volume, 500);
      expect(stats.trainedOn(DateTime.monday), isTrue);
    });

    test('streak ignores an unfinished current week and stops at a gap', () {
      final logs = [
        _log(DateTime(2026, 12, 15), 50),
        _log(DateTime(2026, 12, 8), 50),
        _log(DateTime(2026, 11, 24), 50),
      ];
      expect(goalStreak(logs, wednesday, 1), 2);
      expect(goalStreak([...logs, _log(wednesday, 50)], wednesday, 1), 3);
      expect(goalStreak(logs, wednesday, 2), 0);
    });

    test('full-body sets count half for three muscles, warm-ups never', () {
      final sets = weeklyMuscleSets(
        [
          _log(wednesday, 24, reps: [10, 10], exercise: 'Swing'),
          _log(wednesday, 40, warmUp: true),
          _log(DateTime(2026, 12, 16), 80),
        ],
        const {'Swing': 'Full body', 'Squat': 'Legs'},
        wednesday,
      );
      expect(sets['Legs'], 1);
      expect(sets['Core'], 1);
      expect(sets['Chest'], 0);
    });
  });

  group('coach', () {
    test('adds load only when every planned set hit its reps', () {
      final hit = adviseLoad(_squat, [
        _log(wednesday, 80, reps: [5, 5, 5]),
      ]);
      expect(hit.weight, 85);
      final missed = adviseLoad(_squat, [
        _log(wednesday, 80, reps: [5, 5, 4]),
      ]);
      expect((missed.weight, missed.change), (80, 0));
    });

    test('drops ten percent after two misses at the same load', () {
      final advice = adviseLoad(_squat, [
        _log(wednesday, 80, reps: [5, 4, 3]),
        _log(DateTime(2026, 12, 16), 80, reps: [5, 4, 4]),
      ]);
      expect((advice.weight, advice.change), (72.5, -1));
    });

    test('records need an earlier attempt to beat', () {
      final first = _log(DateTime(2026, 12, 1), 80);
      final second = _log(wednesday, 90);
      expect(recordsIn(first, [first, second]), isEmpty);
      expect(recordsIn(second, [first, second]).single.previous, 80);
    });

    test('personal records keep the heaviest working set', () {
      final records = personalRecords([
        _log(wednesday, 80),
        _log(wednesday, 95),
        _log(wednesday, 120, warmUp: true),
      ]);
      expect(records.single.weight, 95);
    });
  });

  group('plan', () {
    final monday = DateTime(2026, 12, 21);
    PlanDay day(int weekday, {DateTime? since}) => PlanDay(
      weekday: weekday,
      programId: 'p',
      since: since ?? DateTime(2026),
    );

    test('derives a status for each day', () {
      final week = planWeek(
        [day(1), day(2), day(3), day(5)],
        [_log(monday, 50)],
        wednesday,
      );
      expect(week.map((d) => d.status), [
        DayStatus.done,
        DayStatus.missed,
        DayStatus.today,
        DayStatus.rest,
        DayStatus.upcoming,
        DayStatus.rest,
        DayStatus.rest,
      ]);
    });

    test('new and skipped sessions are not missed', () {
      final fresh = planWeek([day(1, since: wednesday)], [], wednesday);
      expect(fresh.first.status, DayStatus.rest);
      final skipped = day(1).toggleSkip(monday);
      expect(
        planWeek([skipped], [], wednesday).first.status,
        DayStatus.skipped,
      );
      expect(skipped.toggleSkip(monday).skipped, isEmpty);
    });
  });

  group('units and plates', () {
    test('nudges land on loadable numbers in either unit', () {
      expect(WeightUnit.kg.nudge(61, 1), 62.5);
      expect(WeightUnit.kg.nudge(61, -1), 60);
      expect(WeightUnit.kg.nudge(0, -1), 0);
      final pounds = WeightUnit.lb.fromKg(WeightUnit.lb.nudge(60, 1));
      expect(pounds, closeTo(135, 0.01));
    });

    test('splits plates over both sides and reports what is missing', () {
      expect(
        loadBar(100, 20, WeightUnit.kg.plates),
        const PlateLoad([25, 15], 0),
      );
      expect(loadBar(61, 20, WeightUnit.kg.plates)!.missing, closeTo(1, 0.01));
      expect(loadBar(15, 20, WeightUnit.kg.plates), isNull);
    });
  });

  test('weight goal estimate needs a trend towards the goal', () {
    BodyEntry entry(int day, double kg) =>
        BodyEntry(id: '$day', date: DateTime(2026, 12, day), weight: kg);
    final trend = weeklyWeightTrend([
      entry(1, 82),
      entry(15, 81),
    ], DateTime(2026, 12, 20));
    expect(trend, closeTo(-0.5, 0.001));
    expect(weeksToGoal(81, 80, trend), 2);
    expect(weeksToGoal(81, 85, trend), isNull);
  });

  test('exercise search filters, sorts and keeps names unique', () {
    const all = [
      Movement(id: '1', name: 'Squat', muscle: 'Legs', equipment: 'Barbell'),
      Movement(id: '2', name: 'Curl', muscle: 'Arms', equipment: 'Dumbbell'),
    ];
    expect(findMovements(all, query: 'legs bar').single.name, 'Squat');
    expect(
      findMovements(
        all,
        sort: MovementSort.mostTrained,
        logs: [_log(wednesday, 50)],
      ).first.name,
      'Squat',
    );
    expect(movementNameProblem(' squat ', all), isNotNull);
    expect(movementNameProblem('Squat', all, id: '1'), isNull);
    expect(Program.problem('Legs', const [_squat, _squat]), isNotNull);
  });

  test('session measures time from the clock and ignores warm-ups', () async {
    var now = wednesday;
    final session = SessionCubit(_program, clock: () => now)
      ..logSet(weight: 20, reps: 10, warmUp: true);
    expect(session.completedSets, 0);
    session.logSet(weight: 60, reps: 5);
    expect(session.state.rest, 90);
    now = now.add(const Duration(seconds: 100));
    session.tick();
    expect((session.state.elapsed, session.state.rest), (100, 0));
    final removed = session.removeSet(1);
    expect(session.completedSets, 0);
    session
      ..restoreSet(1, removed)
      ..logSet(weight: 60, reps: 5)
      ..logSet(weight: 60, reps: 5);
    expect(session.exercise.name, 'Row');
    session.logSet(weight: 40, reps: 8);
    expect(session.isComplete, isTrue);
    session.addSet();
    expect(session.isComplete, isFalse);
    await session.close();
  });

  testWidgets('an unfinished workout can be resumed from home', (tester) async {
    await _pump(tester);
    await tester.open(find.text('View workout'));
    await tester.open(find.text('Start workout'));
    await tester.open(find.text('Log set'));
    expect(find.text('Skip rest'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Keep for later'));
    await settle(tester);
    expect(find.text('Resume workout'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, 900));
    await settle(tester);
    await tester.open(find.text('Resume Push Power'));
    expect(find.text('1/12'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('finishing a workout saves it and shows the summary', (
    tester,
  ) async {
    await _pump(tester);
    await tester.open(find.text('View workout'));
    await tester.open(find.text('Start workout'));
    await tester.open(find.text('Log set'));
    await tester.tap(find.text('Finish'));
    await settle(tester);
    await tester.tap(find.text('Finish').last);
    await settle(tester);
    expect(find.text('How hard was it?'), findsOneWidget);
    await tester.open(find.text('Done'));
    await tester.pageBack();
    await settle(tester);
    expect(find.text('DONE FOR TODAY'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('deleting a program can be undone', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Library'));
    await settle(tester);
    await tester.open(find.text('Yours').first);
    await tester.open(find.text('Hotel Gym'));
    await tester.open(find.byTooltip('Delete program'));
    expect(find.text('Hotel Gym'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Hotel Gym'), findsOneWidget);
    await _close(tester);
  });
}
