import 'package:stridemap/app.dart';
import 'package:stridemap/data/mock_seed.dart';
import 'package:stridemap/domain/activity.dart';
import 'package:stridemap/domain/gear.dart';
import 'package:stridemap/domain/race.dart';
import 'package:stridemap/domain/run.dart';
import 'package:stridemap/domain/run_query.dart';
import 'package:stridemap/domain/run_stats.dart';
import 'package:stridemap/domain/workout.dart';

import 'support/test_app.dart';

Run run(
  String id,
  DateTime at, {
  double km = 5,
  int pace = 300,
  List<int>? splits,
  RunType type = RunType.easy,
  String? shoeId,
  String notes = '',
}) {
  final parts = splits ?? List.filled(km.floor(), pace);
  return Run(
    id: id,
    title: 'Run $id',
    type: type,
    startedAt: at,
    distanceKm: km,
    seconds:
        parts.fold(0, (a, b) => a + b) + ((km - parts.length) * pace).round(),
    splits: parts,
    routeSeed: 1,
    shoeId: shoeId,
    notes: notes,
  );
}

void main() {
  smokeTest(
    name: 'stridemap',
    seed: mockSeed,
    app: (s) => StrideMapApp(services: s),
  );

  final monday = DateTime(2026, 6, 15, 8);

  group('pace and units', () {
    test('pace is safe at zero distance and formatted per unit', () {
      expect(averagePace(100, 0), 0);
      expect(formatPace(0), '--:--');
      expect(DistanceUnit.km.pace(330), '5:30 /km');
      expect(DistanceUnit.mi.pace(330), '8:51 /mi');
      expect(DistanceUnit.mi.toKm(DistanceUnit.mi.fromKm(8)), closeTo(8, 1e-9));
    });

    test('durations parse strictly', () {
      expect(parseDuration('28:30'), 1710);
      expect(parseDuration('1:42:05'), 6125);
      expect(parseDuration('28:75'), isNull);
      expect(parseDuration('28'), isNull);
      expect(parseDuration('0:00'), isNull);
    });
  });

  group('records', () {
    test('best effort finds the fastest consecutive splits', () {
      final r = run('a', monday, km: 4, splits: [350, 300, 310, 340]);
      expect(bestEffort([r], 2)?.seconds, 610);
      expect(bestEffort([r], 5), isNull);
    });

    test('a first-ever distance is not a new record', () {
      final old = run('a', monday, km: 3, pace: 320);
      final next = run(
        'b',
        monday.add(const Duration(days: 1)),
        km: 5,
        pace: 310,
      );
      expect(newRecords(next, [old]).map((e) => e.km), [1, 3]);
      expect(recordHistory([next, old], 3).map((e) => e.seconds), [960, 930]);
    });

    test('ghost time interpolates inside a kilometre', () {
      final r = run('a', monday, km: 2.5, splits: [300, 320], pace: 340);
      expect(r.timeAt(1.5), 460);
      expect(r.timeAt(2.5), r.seconds);
      expect(r.timeAt(3), isNull);
    });
  });

  group('weeks', () {
    test('week start follows the chosen first day', () {
      final sunday = DateTime(2026, 6, 14, 10);
      expect(weekStart(sunday, DateTime.monday), DateTime(2026, 6, 8));
      expect(weekStart(sunday, DateTime.sunday), DateTime(2026, 6, 14));
    });

    test('an empty current week keeps the streak', () {
      final runs = [
        run('a', monday.subtract(const Duration(days: 3))),
        run('b', monday.subtract(const Duration(days: 10))),
        run('c', monday.subtract(const Duration(days: 30))),
      ];
      expect(weekStreak(runs, monday, DateTime.monday), 2);
    });

    test('prediction ignores efforts older than 90 days', () {
      final stale = run('a', monday.subtract(const Duration(days: 120)));
      expect(predictSeconds([stale], 10, monday), isNull);
      final fresh = run('b', monday, km: 5);
      expect(predictSeconds([fresh], 10, monday), closeTo(3127, 2));
    });
  });

  group('plan', () {
    Workout workout(String id, DateTime date, double km) => Workout(
      id: id,
      date: date.dateOnly,
      type: RunType.easy,
      distanceKm: km,
    );

    test('one run completes one workout and needs 80% of the distance', () {
      final plan = [workout('w1', monday, 5), workout('w2', monday, 6)];
      final matches = matchWorkouts(plan, [run('a', monday)]);
      expect(matches.keys, ['w2']);
      expect(matchWorkouts(plan, [run('a', monday, km: 3.9)]), isEmpty);
    });

    test('status distinguishes missed, today and skipped', () {
      final past = workout('w', monday.subtract(const Duration(days: 1)), 5);
      expect(workoutStatus(past, null, monday), WorkoutStatus.missed);
      expect(
        workoutStatus(past.copyWith(skipped: true), null, monday),
        WorkoutStatus.skipped,
      );
      expect(
        workoutStatus(workout('w', monday, 5), null, monday),
        WorkoutStatus.today,
      );
    });

    test('generated plan stays before race day and tapers', () {
      var n = 0;
      final race = monday.add(const Duration(days: 42));
      final plan = generatePlan(
        now: monday,
        raceDay: race,
        raceKm: 21.1,
        weeklyKm: 30,
        daysPerWeek: 4,
        newId: () => '${n++}',
      );
      expect(plan.every((w) => w.date.isBefore(race.dateOnly)), isTrue);
      expect(plan.first.date.isAfter(monday), isTrue);
      double week(int i) => plan
          .where(
            (w) =>
                w.date.difference(monday.dateOnly).inHours ~/ 24 - 1 >= i * 7 &&
                w.date.difference(monday.dateOnly).inHours ~/ 24 - 1 <
                    i * 7 + 7,
          )
          .fold(0, (s, w) => s + w.distanceKm);
      expect(week(1), greaterThan(week(0)));
      expect(week(3), lessThan(week(2)));
      expect(week(5), lessThan(week(4)));
      expect(
        generatePlan(
          now: monday,
          raceDay: monday,
          raceKm: 10,
          weeklyKm: 30,
          daysPerWeek: 4,
          newId: () => 'x',
        ),
        isEmpty,
      );
    });
  });

  test('shoe wear changes at 85% and 100% and is announced once', () {
    const shoe = Shoe(
      id: 's',
      name: 'Test',
      brand: 'B',
      color: 0,
      startKm: 80,
      limitKm: 100,
    );
    final runs = [
      run('a', monday, km: 6, shoeId: 's'),
      run('b', monday.add(const Duration(days: 1)), shoeId: 's'),
    ];
    expect(shoeKm(shoe, runs), 91);
    expect(shoeWear(shoe, 84), ShoeWear.fresh);
    expect(shoeWear(shoe, 100), ShoeWear.replace);
    final items = buildActivity(
      runs: runs,
      shoes: const [shoe],
      workouts: const [],
      races: const [],
      weeklyGoalKm: 10,
      firstDay: DateTime.monday,
      unit: DistanceUnit.km,
      now: monday.add(const Duration(days: 2)),
    );
    expect(items.where((i) => i.kind == ActivityKind.shoe), hasLength(1));
    expect(
      items.where((i) => i.kind == ActivityKind.weeklyGoal).single.targetId,
      'b',
    );
  });

  test('query filters and sorts; csv neutralises formulas', () {
    final runs = [
      run('a', monday, km: 5, notes: '=1+1, "x"'),
      run('b', monday.add(const Duration(days: 1)), km: 12, type: RunType.long),
    ];
    expect(const RunQuery().apply(runs).first.id, 'b');
    expect(const RunQuery(minKm: 10).apply(runs).single.id, 'b');
    expect(const RunQuery(text: '1+1').apply(runs).single.id, 'a');
    expect(runsToCsv(runs), contains('"\'=1+1, ""x"""'));
  });

  test('race day counting ignores the clock', () {
    final race = Race(
      id: 'r',
      name: 'R',
      location: '',
      date: DateTime(2026, 6, 16, 7),
      distanceKm: 10,
      targetSeconds: 3000,
    );
    expect(race.daysLeft(DateTime(2026, 6, 15, 23)), 1);
    expect(nextRace([race], DateTime(2026, 6, 17)), isNull);
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'stridemap',
    seed: mockSeed,
    app: (s) => StrideMapApp(services: s),
  );

  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('a live run is counted down, saved and listed', (tester) async {
    await launch(tester);
    await tester.tap(find.text('START'));
    await settle(tester);
    expect(find.text('Tap to start now'), findsOneWidget);
    await tester.tap(find.text('Tap to start now'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Finish'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Canary lap');
    await tester.tap(find.text('Save run'));
    await settle(tester);
    expect(find.text('Canary lap'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Runs'));
    await settle(tester);
    expect(find.text('Canary lap'), findsWidgets);
    await shutDown(tester);
  });

  testWidgets('a deleted run can be restored', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Runs'));
    await settle(tester);
    await tester.tap(find.text('Shake-out before work'));
    await settle(tester);
    await tester.tap(find.byTooltip('Delete run'));
    await settle(tester);
    expect(find.text('Shake-out before work'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Shake-out before work'), findsOneWidget);
    await shutDown(tester);
  });
}
