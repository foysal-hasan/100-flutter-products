import 'dart:math';

import 'package:mathsprint/app.dart';
import 'package:mathsprint/data/mappers.dart';
import 'package:mathsprint/data/mock_seed.dart';
import 'package:mathsprint/domain/coach.dart';
import 'package:mathsprint/domain/daily.dart';
import 'package:mathsprint/domain/duel.dart';
import 'package:mathsprint/domain/facts.dart';
import 'package:mathsprint/domain/player.dart';
import 'package:mathsprint/domain/preset.dart';
import 'package:mathsprint/domain/run.dart';
import 'package:mathsprint/domain/skill.dart';
import 'package:mathsprint/domain/trick.dart';
import 'package:mathsprint/presentation/cubits/duel_cubit.dart';
import 'package:mathsprint/presentation/cubits/run_cubit.dart';
import 'support/test_app.dart';

/// Independent evaluation of the notation used in problems.
int evaluate(String text) {
  int product(String term) {
    final parts = term.trim().split(' ');
    var value = int.parse(parts.first);
    for (var i = 1; i < parts.length; i += 2) {
      final next = int.parse(parts[i + 1]);
      if (parts[i] == '÷') expect(value % next, 0, reason: text);
      value = parts[i] == '×' ? value * next : value ~/ next;
    }
    return value;
  }

  int sum(String part) {
    final terms = part.split(RegExp(' [+−] '));
    final signs = RegExp(' ([+−]) ').allMatches(part).toList();
    var value = product(terms.first);
    for (final (i, sign) in signs.indexed) {
      final term = product(terms[i + 1]);
      value += sign.group(1) == '+' ? term : -term;
    }
    return value;
  }

  if (text.startsWith('root of ')) {
    final square = int.parse(text.substring(8));
    final root = sqrt(square).round();
    expect(root * root, square);
    return root;
  }
  if (text.endsWith('²')) {
    return pow(int.parse(text.substring(0, text.length - 1)), 2).toInt();
  }
  if (text.contains('% of ')) {
    final [percent, base] = text.split('% of ').map(int.parse).toList();
    expect(percent * base % 100, 0, reason: text);
    return percent * base ~/ 100;
  }
  final bracket = RegExp(r'\((.+)\)').firstMatch(text);
  return sum(
    bracket == null
        ? text
        : text.replaceFirst(bracket.group(0)!, '${sum(bracket.group(1)!)}'),
  );
}

void main() {
  smokeTest(
    name: 'mathsprint',
    seed: mockSeed,
    app: (s) => MathSprintApp(services: s),
  );

  final now = DateTime(2026, 3, 11, 15);
  final player = Player(
    id: 'p',
    name: 'Pat',
    icon: 'star',
    color: 0,
    createdAt: now,
  );

  Answer answer(Problem problem, {bool right = true, int ms = 2000}) => Answer(
    problem: problem,
    given: right ? problem.answer : problem.answer + 1,
    ms: ms,
  );
  final five = ProblemFactory.addition(2, 3);

  Run run({
    RunKind kind = RunKind.sprint,
    int right = 12,
    int wrong = 0,
    int ms = 2000,
    int level = 1,
    int daysAgo = 0,
    Skill? skill = Skill.addition,
    List<Answer>? answers,
    int total = 60000,
  }) => Run(
    id: '$kind$right$wrong$daysAgo',
    playerId: 'p',
    kind: kind,
    title: 'x',
    skill: skill,
    level: level,
    at: DateTime(2026, 3, 11 - daysAgo, 9),
    ms: total,
    limitSeconds: kind == RunKind.sprint ? 60 : 0,
    answers:
        answers ??
        [
          for (var i = 0; i < right; i++) answer(five, ms: ms),
          for (var i = 0; i < wrong; i++) answer(five, right: false, ms: ms),
        ],
  );

  group('problems', () {
    test('every generated answer is right, whole and not negative', () {
      final factory = ProblemFactory(Random(11));
      for (final skill in Skill.values) {
        for (var level = 1; level <= maxLevel; level++) {
          for (var i = 0; i < 80; i++) {
            final problem = factory.next(skill, level);
            expect(problem.answer, greaterThanOrEqualTo(0));
            if (skill == Skill.missing) {
              final [left, result] = problem.solved.split(' = ');
              expect(evaluate(left), int.parse(result), reason: problem.solved);
            } else {
              expect(
                evaluate(problem.text),
                problem.answer,
                reason: problem.text,
              );
            }
          }
        }
      }
    });

    test('tricks and their examples are correct', () {
      final random = Random(3);
      for (final trick in mockSeed['tricks']!.map(trickFromJson)) {
        for (final example in trick.examples) {
          expect(
            evaluate(example.problem),
            int.parse(example.answer),
            reason: example.problem,
          );
        }
        for (var i = 0; i < 60; i++) {
          final problem = trick.drill.next(random);
          expect(evaluate(problem.text), problem.answer, reason: problem.text);
        }
      }
      expect(
        mockSeed['tricks']!.map(trickFromJson).map((t) => t.drill).toSet(),
        Drill.values.toSet(),
      );
    });

    test('duel options contain the answer and four different numbers', () {
      final factory = ProblemFactory(Random(5));
      for (var i = 0; i < 100; i++) {
        final problem = factory.next(Skill.subtraction, 1);
        final options = factory.options(problem);
        expect(options.toSet(), hasLength(4));
        expect(options, contains(problem.answer));
        expect(options.every((n) => n >= 0), isTrue);
      }
    });

    test('solved text fills the gap', () {
      const gap = Problem(skill: Skill.missing, text: '8 + ? = 15', answer: 7);
      expect(gap.solved, '8 + 7 = 15');
      expect(five.solved, '2 + 3 = 5');
    });
  });

  group('runs', () {
    test('score grows with the level', () {
      expect(run(right: 10).score, 100);
      expect(run(right: 10, level: 4).score, 160);
    });
    test('a marathon is won by time plus penalties', () {
      final clean = run(kind: RunKind.marathon, right: 20, total: 70000);
      final hasty = run(
        kind: RunKind.marathon,
        right: 18,
        wrong: 2,
        total: 62000,
      );
      expect(clean.beats(hasty), isTrue);
      expect(hasty.marathonMs, 72000);
    });
    test('records compare only equal runs', () {
      final runs = [run(right: 20, level: 2), run(right: 9), run(right: 14)];
      final best = bestRun(
        runs,
        kind: RunKind.sprint,
        skill: Skill.addition,
        level: 1,
        limitSeconds: 60,
      );
      expect(best!.correct, 14);
      expect(
        bestRun(
          runs,
          kind: RunKind.sprint,
          skill: Skill.addition,
          level: 1,
          limitSeconds: 30,
        ),
        isNull,
      );
    });
    test('the rival moves with its original pace', () {
      final rival = run(right: 5, ms: 2000);
      expect(rival.correctAfter(1999), 0);
      expect(rival.correctAfter(4000), 2);
      expect(rival.correctAfter(60000), 5);
    });
  });

  group('levels', () {
    int next(Run r, {Run? previous, int current = 1}) =>
        levelAfter(r, current: current, previous: previous);
    test('fast and accurate runs move up', () {
      expect(next(run()), 2);
      expect(next(run(right: 11)), 1, reason: 'too few answers');
      expect(next(run(right: 12, wrong: 2)), 1, reason: '86% right');
      expect(next(run(ms: 4000)), 1, reason: 'too slow');
      expect(next(run(kind: RunKind.practice)), 1);
      expect(next(run(level: maxLevel), current: maxLevel), maxLevel);
    });
    test('only two weak runs in a row move down', () {
      final weak = run(right: 3, wrong: 4, level: 3);
      expect(next(weak, current: 3), 3);
      expect(next(weak, current: 3, previous: weak), 2);
      expect(next(weak, current: 3, previous: run(level: 3)), 3);
    });
    test('running below your level changes nothing', () {
      expect(next(run(), current: 4), 4);
    });
  });

  group('times tables', () {
    Run times(List<(int, int, bool, int)> facts, {int daysAgo = 0}) => run(
      skill: Skill.multiplication,
      daysAgo: daysAgo,
      answers: [
        for (final (a, b, right, ms) in facts)
          answer(ProblemFactory.multiplication(a, b), right: right, ms: ms),
      ],
    );
    test('both orders and division count for the same fact', () {
      expect(factKey(8, 7), '7x8');
      expect(ProblemFactory.division(56, 8).fact, '7x8');
      expect(factKey(1, 5), isNull);
      expect(factKey(13, 5), isNull);
      expect(FactBook(const []).all, hasLength(66));
    });
    test('states follow speed and the latest answer', () {
      final book = FactBook([
        times([(7, 8, true, 3000), (8, 7, true, 3500)], daysAgo: 1),
        times([(6, 9, true, 2000), (4, 4, true, 6000), (4, 4, true, 7000)]),
        times([(3, 3, false, 1000)]),
      ]);
      expect(book.of(8, 7).state, FactState.fast);
      expect(book.of(6, 9).state, FactState.learning, reason: 'seen once');
      expect(book.of(4, 4).state, FactState.learning);
      expect(book.of(3, 3).state, FactState.weak);
      expect(book.troubleSpots().map((f) => f.key), ['3x3', '4x4', '6x9']);
      final slipped = FactBook([
        times([(7, 8, true, 3000), (8, 7, true, 3500)], daysAgo: 1),
        times([(7, 8, false, 1000)]),
      ]);
      expect(slipped.of(7, 8).state, FactState.weak);
    });
    test('a drill asks each fact both ways', () {
      final facts = FactBook(const []).table(7).take(3).toList();
      final drill = FactBook.drill(facts, Random(1));
      expect(drill, hasLength(6));
      expect(drill.map((p) => p.fact).toSet(), hasLength(3));
    });
  });

  group('daily set', () {
    test('is equal on the same day only', () {
      expect(dailySet(now), dailySet(DateTime(2026, 3, 11)));
      expect(dailySet(now), isNot(dailySet(DateTime(2026, 3, 12))));
      expect(dailySet(now), hasLength(dailyCount));
    });
    test('streak allows an open today', () {
      final runs = [
        for (final d in [1, 2, 4]) run(kind: RunKind.daily, daysAgo: d),
      ];
      expect(dailyStreak(runs, now), 2);
      expect(dailyStreak(runs, DateTime(2026, 3, 13)), 0);
    });
  });

  group('running', () {
    RunCubit start(RunKind kind, {int count = 0, bool autoCheck = true}) =>
        RunCubit(
          RunConfig(
            kind: kind,
            title: 'x',
            level: 1,
            count: count,
            next: (i) => ProblemFactory.addition(10 + i, 5),
          ),
          autoCheck: autoCheck,
          countdownMs: 0,
        );
    void type(RunCubit cubit, int number) =>
        '$number'.split('').forEach(cubit.type);

    test('checks once enough digits are typed', () {
      final cubit = start(RunKind.marathon, count: 3)..type('1');
      expect(cubit.state.answers, isEmpty);
      cubit.type('5');
      expect(cubit.state.answers.single.isCorrect, isTrue);
      expect(cubit.state.problem.text, '11 + 5');
      cubit.close();
    });
    test('without auto check the tick decides', () {
      final cubit = start(RunKind.marathon, count: 3, autoCheck: false);
      type(cubit, 16);
      cubit
        ..erase()
        ..type('5')
        ..submit();
      expect(cubit.state.correct, 1);
      cubit.close();
    });
    test('one strike ends on the first mistake', () {
      final cubit = start(RunKind.survival);
      type(cubit, 15);
      type(cubit, 99);
      expect(cubit.state.isFinished, isTrue);
      expect(cubit.state.correct, 1);
      cubit.close();
    });
    test('practice shows the solution and repeats missed problems', () {
      final cubit = start(RunKind.practice, count: 2);
      type(cubit, 99);
      expect(cubit.state.isShowingMiss, isTrue);
      type(cubit, 15);
      expect(cubit.state.answers, hasLength(1), reason: 'locked');
      cubit.acknowledge();
      type(cubit, 16);
      expect(cubit.state.isFinished, isFalse);
      type(cubit, 15);
      expect(cubit.state.isFinished, isTrue);
      expect(cubit.state.answers, hasLength(3));
      cubit.close();
    });
  });

  test('a duel ends at the target and a miss locks one side', () {
    final cubit = DuelCubit(
      skill: Skill.addition,
      levels: const [1, 3],
      target: 2,
      factory: ProblemFactory(Random(2)),
    );
    final top = cubit.state.sides[1];
    cubit.pick(1, top.options.firstWhere((o) => o != top.problem.answer));
    cubit.pick(1, top.problem.answer);
    expect(cubit.state.sides[1].score, 0);
    for (var i = 0; i < 2; i++) {
      cubit.pick(0, cubit.state.sides[0].problem.answer);
    }
    expect(cubit.state.winner, 0);
    cubit.pick(0, cubit.state.sides[0].problem.answer);
    expect(cubit.state.sides[0].score, 2);
    cubit.close();
  });

  test('head to head counts both seat orders', () {
    final duels = mockSeed['duels']!.map(duelFromJson).toList();
    expect(headToHead(duels, 'alex', 'mia'), (2, 1));
    expect(headToHead(duels, 'mia', 'alex'), (1, 2));
    expect(headToHead(const <DuelResult>[], 'a', 'b'), (0, 0));
  });

  test('worksheets have two columns and an answer key', () {
    final text = worksheetText('Test', [
      ProblemFactory.addition(1, 2),
      const Problem(skill: Skill.missing, text: '4 + ? = 9', answer: 5),
      ProblemFactory.addition(3, 3),
    ]);
    expect(text, contains('1.  1 + 2 = ____'));
    expect(text, contains('2.  4 + ? = 9'));
    expect(text, endsWith('Answers: 1) 3  2) 5  3) 6'));
    expect(text.split('\n')[4], contains('3.  3 + 3'));
  });

  group('coach', () {
    CoachTip tip(List<Run> runs) => coachTip(player, runs, now);
    test('starts new players and protects a streak', () {
      expect(tip(const []).kind, TipKind.start);
      expect(
        tip([
          run(kind: RunKind.daily, daysAgo: 1),
          run(kind: RunKind.daily, daysAgo: 2),
        ]).kind,
        TipKind.daily,
      );
    });
    test('points to skills that were not trained this week', () {
      final result = tip([run(right: 5, wrong: 3)]);
      expect(result.kind, TipKind.neglected);
      expect(result.skill, Skill.subtraction);
    });
  });

  test('seeded runs survive JSON and match their notation', () {
    for (final json in mockSeed['runs']!) {
      final parsed = runFromJson(json);
      expect(runFromJson(runToJson(parsed)), parsed);
      expect(parsed.answers, isNotEmpty);
    }
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'mathsprint',
    seed: mockSeed,
    app: (s) => MathSprintApp(services: s),
  );
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('a sprint counts down, runs out and is saved', (tester) async {
    await launch(tester);
    await tester.open(find.text('Order of operations'));
    await tester.open(find.text('Sprint, 60 s'));
    expect(find.text('60'), findsOneWidget);
    for (var i = 0; i < 63; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    expect(find.text('Finished'), findsOneWidget);
    expect(find.text('0/0'), findsOneWidget);
    await close(tester);
  });

  testWidgets('adds a player who starts with empty progress', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Players').first);
    await settle(tester);
    await tester.tap(find.text('Add player'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField), 'mia');
    await tester.tap(find.text('Create player'));
    await settle(tester);
    expect(
      find.text('There is already a player with this name'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField), 'Zoe');
    await tester.tap(find.text('Create player'));
    await settle(tester);
    expect(find.text('0 of 5 runs this week'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Run your first sprint'), findsOneWidget);
    await close(tester);
  });

  testWidgets('deletes a mix and restores it', (tester) async {
    await launch(tester);
    await tester.open(find.byTooltip('Edit Shopping maths'));
    await tester.tap(find.byTooltip('Delete mix'));
    await settle(tester);
    expect(find.text('Shopping maths'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Shopping maths'), findsOneWidget);
    await close(tester);
  });
}
