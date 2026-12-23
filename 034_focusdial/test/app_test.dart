import 'package:focusdial/app.dart';
import 'package:focusdial/data/mappers.dart';
import 'package:focusdial/data/mock_seed.dart';
import 'package:focusdial/domain/focus.dart';
import 'package:focusdial/domain/insights.dart';
import 'package:focusdial/domain/plan.dart';
import 'package:focusdial/domain/timer.dart';
import 'package:focusdial/presentation/cubits/timer_cubit.dart';

import 'support/test_app.dart';

final _day = DateTime(2026, 5, 13);

FocusSession _session(
  String id,
  DateTime start, {
  int minutes = 25,
  String? task,
  bool completed = true,
  int rating = 0,
  List<DistractionReason> distractions = const [],
}) => FocusSession(
  id: id,
  startedAt: start,
  minutes: minutes,
  taskId: task,
  completed: completed,
  rating: rating,
  distractions: distractions,
);

PlanBlock _block(
  String id,
  int start, {
  int length = 60,
  int rounds = 2,
  String task = 't',
  DateTime? day,
}) => PlanBlock(
  id: id,
  day: day ?? _day,
  start: start,
  rounds: rounds,
  length: length,
  taskId: task,
  presetId: 'classic',
);

void main() {
  smokeTest(
    name: 'focusdial',
    seed: mockSeed,
    app: (s) => FocusdialApp(services: s),
  );

  group('timer', () {
    late DateTime now;
    late List<FocusSession> logged;
    late TimerState saved;

    TimerCubit build({bool auto = false}) {
      final cubit = TimerCubit(
        onSession: logged.add,
        onChanged: (state) => saved = state,
        autoStart: (_) => auto,
        now: () => now,
      );
      addTearDown(cubit.close);
      return cubit;
    }

    setUp(() {
      now = DateTime(2026, 1, 1, 9);
      logged = [];
    });

    test('a long break follows every fourth round', () {
      expect(nextPhase(Phase.focus, 3, 4), Phase.shortBreak);
      expect(nextPhase(Phase.focus, 4, 4), Phase.longBreak);
      expect(nextPhase(Phase.focus, 0, 4), Phase.shortBreak);
      expect(nextPhase(Phase.longBreak, 4, 4), Phase.focus);
    });

    test('pauses do not count towards the session', () {
      final cubit = build()
        ..linkTask('t1')
        ..start();
      now = now.add(const Duration(minutes: 10));
      cubit.pause();
      now = now.add(const Duration(minutes: 30));
      cubit.start();
      now = now.add(const Duration(minutes: 5));
      cubit.tick();
      expect(cubit.state.remaining, const Duration(minutes: 10));
      now = now.add(const Duration(minutes: 10));
      cubit.tick();
      expect(logged.single.minutes, 25);
      expect(logged.single.taskId, 't1');
      expect(logged.single.startedAt, DateTime(2026, 1, 1, 9));
      expect(cubit.state.phase, Phase.shortBreak);
      expect(cubit.state.completedRounds, 1);
    });

    test('ending early logs a partial session that is no round', () {
      final cubit = build()..start();
      now = now.add(const Duration(minutes: 12, seconds: 40));
      cubit.finish();
      expect(logged.single.minutes, 12);
      expect(logged.single.completed, isFalse);
      expect(cubit.state.completedRounds, 0);
      cubit
        ..finish()
        ..start();
      now = now.add(const Duration(seconds: 50));
      expect(cubit.finish(), isNull);
      expect(logged.length, 1);
    });

    test('counting up earns a break of a fifth', () {
      final cubit = build()
        ..selectPreset(
          const TimerPreset(id: 'f', name: 'Flow', openEnded: true),
        )
        ..start();
      now = now.add(const Duration(minutes: 52));
      cubit.tick();
      expect(cubit.state.display, const Duration(minutes: 52));
      cubit.finish();
      expect(logged.single.completed, isTrue);
      expect(cubit.state.length, const Duration(minutes: 11));
      expect(earnedBreak(const Duration(hours: 5)).inMinutes, 30);
    });

    test('phases follow automatically only while someone is there', () {
      final present = build(auto: true)..start();
      now = now.add(const Duration(minutes: 25, seconds: 1));
      present.tick();
      expect(present.state.phase, Phase.shortBreak);
      expect(present.state.running, isTrue);

      final away = build(auto: true)..start();
      now = now.add(const Duration(hours: 3));
      away.tick();
      expect(away.state.running, isFalse);
    });

    test('a round that ended while the app was closed is logged', () {
      build()
        ..linkTask('t1')
        ..addDistraction(DistractionReason.phone)
        ..start();
      final json = timerToJson(saved);
      now = now.add(const Duration(hours: 2));
      final next = build()..restore(timerFromJson(json));
      expect(logged.single.minutes, 25);
      expect(logged.single.distractions, [DistractionReason.phone]);
      expect(next.state.phase, Phase.shortBreak);
    });

    test('the dial only turns before a round starts', () {
      final cubit = build()..setMinutes(40);
      expect(cubit.state.remaining.inMinutes, 40);
      cubit
        ..start()
        ..setMinutes(10);
      expect(cubit.state.length!.inMinutes, 40);
    });
  });

  group('plan', () {
    test('length counts the breaks between rounds', () {
      expect(TimerPreset.classic.lengthOf(1), 25);
      expect(TimerPreset.classic.lengthOf(4), 115);
      expect(TimerPreset.classic.lengthOf(5), 155);
    });

    test('touching blocks do not overlap', () {
      final others = [_block('a', 600)];
      expect(findOverlap(_block('b', 660), others), isNull);
      expect(findOverlap(_block('b', 659), others)!.id, 'a');
      expect(findOverlap(_block('a', 610), others), isNull);
      expect(
        findOverlap(_block('b', 610, day: DateTime(2026, 5, 14)), others),
        isNull,
      );
    });

    test('finds the first gap that is long enough', () {
      final day = [_block('b', 700), _block('a', 600)];
      expect(nextFreeStart(day, 30, 602), 660);
      expect(nextFreeStart(day, 60, 602), 760);
      expect(nextFreeStart(day, 60, 500), 500);
      expect(nextFreeStart(day, 60, 1400), isNull);
    });

    test('sessions fill the blocks of their task in order', () {
      final done = roundsDone(
        [
          _block('late', 900),
          _block('early', 540),
          _block('other', 700, task: 'x'),
        ],
        [
          for (var i = 0; i < 3; i++)
            _session('$i', _day.add(Duration(hours: 9 + i)), task: 't'),
          _session('p', _day, task: 't', completed: false),
        ],
      );
      expect(done, {'early': 2, 'late': 1, 'other': 0});
    });

    test('leftovers move into free slots and never overlap', () {
      final moved = carryOver(
        [_block('x', 540), _block('y', 600)],
        [_block('a', 600, day: DateTime(2026, 5, 14))],
        DateTime(2026, 5, 14),
        590,
      );
      expect(moved.map((b) => b.start), [660, 720]);
      expect(moved.first.day, DateTime(2026, 5, 14));
      expect(carryOver([_block('x', 540)], const [], _day, 1420), isEmpty);
    });
  });

  group('insights', () {
    DateTime at(int daysAgo, [int hour = 10]) =>
        DateTime(2026, 5, 13 - daysAgo, hour);

    test('streaks tolerate an unfinished today', () {
      final sessions = [
        _session('a', at(1), minutes: 60),
        _session('b', at(2), minutes: 30),
        _session('c', at(2, 15), minutes: 30),
        _session('d', at(4), minutes: 90),
      ];
      expect(goalStreak(sessions, _day, 60), 2);
      expect(goalStreak(sessions, _day, 61), 0);
      expect(bestStreak(sessions, 60), 2);
      expect(sessionsWithin(sessions, _day, 2).single.id, 'a');
    });

    test('the heatmap finds the best two hours', () {
      final map = focusHeatmap([
        _session('a', at(0, 9), minutes: 50),
        _session('b', at(1, 8), minutes: 25),
        _session('c', at(0, 15), minutes: 60),
      ]);
      expect(map[2][4], 50);
      expect(bestHour(map), 8);
      expect(bestHour(focusHeatmap(const [])), isNull);
    });

    test('ratings ignore unrated sessions and reasons are ranked', () {
      final sessions = [
        _session('a', _day, rating: 4, distractions: [DistractionReason.noise]),
        _session('b', _day, rating: 5),
        _session(
          'c',
          _day,
          distractions: [DistractionReason.phone, DistractionReason.phone],
        ),
      ];
      expect(averageRating(sessions), 4.5);
      expect(distractionCounts(sessions).first, (DistractionReason.phone, 2));
    });

    test('estimate accuracy uses finished tasks only', () {
      const tasks = [
        FocusTask(id: 'a', title: 'A', estimate: 2, done: true),
        FocusTask(id: 'b', title: 'B', estimate: 1),
      ];
      final sessions = [
        for (var i = 0; i < 3; i++) _session('$i', _day, task: 'a'),
        _session('x', _day, task: 'b'),
      ];
      expect(estimateRatio(tasks, sessions), 1.5);
      expect(estimateRatio(const [], sessions), isNull);
    });

    test('CSV quotes separators and quotes', () {
      const task = FocusTask(id: 'a', title: 'Read, write', estimate: 1);
      final csv = sessionsCsv(
        [
          _session(
            '1',
            DateTime(2026, 5, 13, 9, 5),
            task: 'a',
          ).copyWith(note: 'Say "hi"'),
        ],
        (id) => id == 'a' ? task : null,
        (_) => null,
      );
      expect(
        csv.split('\n').last,
        '2026-05-13 09:05,25,yes,,"Read, write",,0,"Say ""hi"""',
      );
    });
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(840, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'focusdial',
      seed: mockSeed,
      app: (s) => FocusdialApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('links a task, starts, pauses and resets', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Link a task'));
    await settle(tester);
    await tester.tap(find.text('Refactor payment module').last);
    await settle(tester);
    await tester.open(find.text('Start'));
    expect(find.text('Got distracted?'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await settle(tester);
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.byTooltip('Reset'));
    await settle(tester);
    expect(find.text('Start'), findsOneWidget);
    await close(tester);
  });

  testWidgets('turning the ring sets the length', (tester) async {
    await launch(tester);
    final center = tester.getCenter(find.text('25:00'));
    final gesture = await tester.startGesture(center + const Offset(0, 130));
    await gesture.moveBy(const Offset(-60, -10));
    await gesture.moveTo(center + const Offset(-130, 0));
    await gesture.up();
    await settle(tester);
    expect(find.text('45:00'), findsOneWidget);
    await close(tester);
  });

  testWidgets('booking over another block is refused', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Plan'));
    await settle(tester);
    await tester.tap(find.text('Study linear algebra'));
    await settle(tester);
    expect(find.textContaining('14:00 to 15:25'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('Increase'));
      await tester.pump();
    }
    expect(find.textContaining('Overlaps Practise piano'), findsOneWidget);
    await close(tester);
  });
}
