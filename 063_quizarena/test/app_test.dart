import 'package:quizarena/app.dart';
import 'package:quizarena/data/mappers.dart';
import 'package:quizarena/data/mock_seed.dart';
import 'package:quizarena/domain/career.dart';
import 'package:quizarena/domain/duel.dart';
import 'package:quizarena/domain/game_record.dart';
import 'package:quizarena/domain/notice.dart';
import 'package:quizarena/domain/player.dart';
import 'package:quizarena/domain/question.dart';
import 'package:quizarena/domain/quiz.dart';
import 'package:quizarena/domain/ranking.dart';
import 'package:quizarena/domain/scoring.dart';
import 'package:quizarena/presentation/cubits/game_cubit.dart';
import 'package:quizarena/presentation/widgets/game_controls.dart';
import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'quizarena',
    seed: mockSeed,
    app: (s) => QuizArenaApp(services: s),
  );

  // A Wednesday.
  final now = DateTime(2026, 3, 11, 15);
  final bank = mockSeed['questions']!.map(questionFromJson).toList();
  final quizzes = mockSeed['quizzes']!.map(quizFromJson).toList();

  GameRecord game({
    GameMode mode = GameMode.quick,
    int daysAgo = 0,
    List<bool> answers = const [true, true, true, true, true],
    int points = 100,
    List<String>? ids,
  }) => GameRecord(
    id: 'g$daysAgo${mode.name}',
    mode: mode,
    label: 'x',
    playedAt: DateTime(2026, 3, 11 - daysAgo, 12),
    seconds: 30,
    answers: [
      for (final (i, ok) in answers.indexed)
        GivenAnswer(
          questionId: ids?[i] ?? bank[i].id,
          picked: 0,
          isCorrect: ok,
          points: ok ? points : 0,
        ),
    ],
  );

  Duel duel({
    List<int> mine = const [],
    List<int> theirs = const [100, 100],
    int createdHoursAgo = 1,
    DateTime? replies,
  }) => Duel(
    id: 'd',
    opponentId: 'p',
    questionIds: const ['a', 'b'],
    createdAt: now.subtract(Duration(hours: createdHoursAgo)),
    myPoints: mine,
    theirPoints: theirs,
    repliesAt: replies ?? now.subtract(const Duration(minutes: 1)),
  );

  group('question bank', () {
    test('has 15 playable questions per category', () {
      for (final category in QuizCategory.values) {
        final own = bank.where((q) => q.category == category);
        expect(own, hasLength(15));
        expect({for (final q in own) q.difficulty}, hasLength(3));
      }
      for (final q in [...bank, ...quizzes.expand((q) => q.questions)]) {
        expect(q.problem, isNull, reason: q.text);
        expect(q.options, hasLength(4));
        expect(q.explanation, isNotEmpty);
      }
    });
    test('right answers are spread over all positions', () {
      expect({for (final q in bank) q.answer}, {0, 1, 2, 3});
    });
  });

  group('scoring', () {
    int points({
      Difficulty difficulty = Difficulty.easy,
      int left = 0,
      int streak = 0,
    }) => answerPoints(
      difficulty: difficulty,
      secondsLeft: left,
      secondsTotal: 20,
      streak: streak,
    );
    test('rewards speed, difficulty and streaks', () {
      expect(points(), 100);
      expect(points(left: 10), 150);
      expect(points(difficulty: Difficulty.hard, left: 20), 300);
      expect(points(streak: 2), 140);
    });
    test('caps the streak bonus and extra time', () {
      expect(points(streak: 12), 200);
      expect(points(left: 30), 200);
    });
    test('survival speeds up but stays playable', () {
      expect(survivalSeconds(20, 0), 20);
      expect(survivalSeconds(20, 3), 18);
      expect(survivalSeconds(20, 60), 8);
    });
    test('levels need growing amounts of XP', () {
      expect([for (var i = 1; i < 5; i++) xpForLevel(i)], [0, 100, 300, 600]);
      expect(levelFor(99), 1);
      expect(levelFor(100), 2);
      expect(levelProgress(200), 0.5);
    });
  });

  group('daily challenge', () {
    test('is the same for everybody on one day and changes the next', () {
      final today = dailyQuestions(bank, now);
      expect(today, hasLength(7));
      expect({for (final q in today) q.id}, hasLength(7));
      expect({for (final q in today) q.category}, hasLength(6));
      expect(dailyQuestions(bank, DateTime(2026, 3, 11)), today);
      expect(dailyQuestions(bank, DateTime(2026, 3, 12)), isNot(today));
    });
    test('streak counts days in a row and allows an open today', () {
      final career = Career([
        for (final day in [1, 2, 4]) game(mode: GameMode.daily, daysAgo: day),
      ], const {});
      expect(career.dailyStreak(now), 2);
      expect(career.dailyStreak(DateTime(2026, 3, 13)), 0);
    });
  });

  group('duels', () {
    test('status follows turns, replies and the deadline', () {
      expect(duel().statusAt(now), DuelStatus.yourTurn);
      expect(duel(createdHoursAgo: 48).statusAt(now), DuelStatus.expired);
      final future = now.add(const Duration(hours: 1));
      expect(
        duel(mine: [50, 0], replies: future).statusAt(now),
        DuelStatus.waiting,
      );
      expect(duel(mine: [150, 100]).statusAt(now), DuelStatus.won);
      expect(duel(mine: [150, 0]).statusAt(now), DuelStatus.lost);
      expect(duel(mine: [200, 0]).statusAt(now), DuelStatus.draw);
    });
    test('playing first starts the reply clock, answering does not', () {
      const wait = Duration(minutes: 2);
      final first = duel(
        replies: now.add(Duel.duration),
      ).play([10, 10], now, replyIn: wait);
      expect(first.statusAt(now), DuelStatus.waiting);
      expect(first.statusAt(now.add(wait)), DuelStatus.lost);
      final answer = duel().play([10, 10], now, replyIn: wait);
      expect(answer.statusAt(now), DuelStatus.lost);
    });
    test('better opponents score more on average', () {
      int total(double skill) => [
        for (var seed = 0; seed < 40; seed++)
          simulateOpponent(
            bank.take(5).toList(),
            skill: skill,
            seed: seed,
          ).fold(0, (a, b) => a + b),
      ].fold(0, (a, b) => a + b);
      expect(total(0.85), greaterThan(total(0.4)));
    });
    test('an expired duel counts as lost', () {
      final score = headToHead([
        duel(createdHoursAgo: 60),
        duel(mine: [150, 100]),
      ], now);
      expect(score, (won: 1, lost: 1, drawn: 0));
    });
  });

  group('game', () {
    GameCubit start(GameMode mode, {int count = 6}) => GameCubit(
      GameConfig(
        mode: mode,
        label: 'x',
        questions: bank.take(count).toList(),
        seconds: 20,
      ),
    );
    void miss(GameCubit game) => game
      ..answer((game.question.answer + 1) % 4)
      ..next();

    test('survival ends after three mistakes', () {
      final cubit = start(GameMode.survival);
      miss(cubit);
      miss(cubit);
      expect(cubit.isFinished, isFalse);
      miss(cubit);
      expect(cubit.isFinished, isTrue);
      expect(cubit.state.answers, hasLength(3));
      cubit.close();
    });
    test('lifelines work once and never in duels', () {
      final cubit = start(GameMode.quick);
      expect(cubit.use(Lifeline.fiftyFifty), isTrue);
      expect(cubit.state.hidden, hasLength(2));
      expect(cubit.state.hidden, isNot(contains(cubit.question.answer)));
      expect(cubit.use(Lifeline.fiftyFifty), isFalse);
      cubit.close();
      final fair = start(GameMode.duel);
      expect(fair.use(Lifeline.skip), isFalse);
      fair.close();
    });
    test('skipping keeps the streak and is not an answer', () {
      final cubit = start(GameMode.quick);
      cubit
        ..answer(cubit.question.answer)
        ..next()
        ..use(Lifeline.skip);
      expect(cubit.state.index, 2);
      expect(cubit.state.streak, 1);
      expect(cubit.state.answers, hasLength(1));
      cubit.close();
    });
    test('forfeiting counts open questions as wrong', () {
      final cubit = start(GameMode.daily, count: 4);
      cubit
        ..answer(cubit.question.answer)
        ..next()
        ..forfeit();
      expect(cubit.isFinished, isTrue);
      expect(cubit.state.answers, hasLength(4));
      expect(cubit.state.answers.where((a) => a.isCorrect), hasLength(1));
      cubit.close();
    });
  });

  group('career', () {
    final lookup = {for (final q in bank) q.id: q};
    test('practice and custom games do not count for ranks', () {
      final career = Career([
        game(),
        game(mode: GameMode.practice),
        game(mode: GameMode.custom),
        game(daysAgo: 3),
      ], lookup);
      expect(career.weekPoints(now), 500);
      expect(career.totalPoints, 1000);
      expect(game(mode: GameMode.practice).xp, 0);
    });
    test('a corrected mistake disappears', () {
      final wrong = game(daysAgo: 2, answers: [false], ids: [bank.first.id]);
      final right = game(daysAgo: 1, answers: [true], ids: [bank.first.id]);
      expect(Career([wrong], lookup).openMistakes, [bank.first.id]);
      expect(Career([right, wrong], lookup).openMistakes, isEmpty);
    });
    test('best streak is found inside a game', () {
      final record = game(answers: [true, true, false, true]);
      expect(record.bestStreak, 2);
      expect(record.isPerfect, isFalse);
    });
  });

  group('wallet', () {
    const player = Player(id: 'me', coins: 45);
    test('buying needs coins and respects the maximum', () {
      final next = player.buy(Lifeline.fiftyFifty);
      expect(next.coins, 15);
      expect(next.stockOf(Lifeline.fiftyFifty), 1);
      expect(next.blockReason(Lifeline.fiftyFifty), 'Need 15 more coins');
      expect(next.buy(Lifeline.fiftyFifty), next);
      const full = Player(
        id: 'me',
        coins: 500,
        lifelines: {Lifeline.skip: Player.maxStock},
      );
      expect(full.blockReason(Lifeline.skip), 'You hold the maximum');
    });
    test('stock never drops below zero', () {
      expect(player.use(Lifeline.skip), player);
    });
  });

  group('ranking', () {
    Rival rival(String id, List<int> week, {bool friend = false}) => Rival(
      id: id,
      name: id,
      motto: '',
      skill: 0.5,
      favourite: QuizCategory.arts,
      earlierPoints: 1000,
      weekPoints: week,
      isFriend: friend,
    );
    final rivals = [
      rival('Ada', [10, 10, 10, 900, 0, 0, 0], friend: true),
      rival('Bo', [50, 0, 0, 0, 0, 0, 0]),
    ];
    List<Rank> table(RankScope scope, int mine, {bool friends = false}) =>
        rankPlayers(
          rivals: rivals,
          myName: 'Me',
          myPoints: mine,
          scope: scope,
          now: now,
          friendsOnly: friends,
        );
    test('counts only days so far and shares places on ties', () {
      final week = table(RankScope.week, 30);
      expect(week.map((r) => r.name), ['Bo', 'Me', 'Ada']);
      expect(week.map((r) => r.place), [1, 2, 2]);
    });
    test('filters friends and adds earlier points', () {
      final all = table(RankScope.ever, 0, friends: true);
      expect(all.map((r) => r.points), [1030, 0]);
    });
  });

  group('quiz codes', () {
    test('carry a whole quiz', () {
      final quiz = quizzes.first;
      final copy = QuizCode.decode(QuizCode.encode(quiz), now: now)!;
      expect(copy.title, quiz.title);
      expect(copy.id, isNot(quiz.id));
      expect(
        copy.questions.map((q) => (q.text, q.answerText, q.explanation)),
        quiz.questions.map((q) => (q.text, q.answerText, q.explanation)),
      );
    });
    test('reject damaged or foreign text', () {
      final code = QuizCode.encode(quizzes.first);
      for (final bad in [
        '',
        'hello',
        'QA1.',
        'QA1.!!!',
        code.substring(0, 40),
      ]) {
        expect(QuizCode.decode(bad, now: now), isNull, reason: bad);
      }
    });
  });

  test('questions with empty or repeated answers are refused', () {
    Question build(List<String> options) => Question(
      id: 'q',
      category: QuizCategory.arts,
      difficulty: Difficulty.easy,
      text: 'Why?',
      options: options,
      answer: 0,
    );
    expect(build(['a', 'b', '', 'd']).problem, 'Fill in every answer');
    expect(build(['a', 'A ', 'c', 'd']).problem, 'Two answers are the same');
    expect(build(['a', 'b', 'c', 'd']).problem, isNull);
  });

  test('inbox warns before a duel expires', () {
    final notices = noticesFor(
      now: now,
      career: Career([game(mode: GameMode.daily)], const {}),
      player: const Player(id: 'me'),
      duels: [duel(createdHoursAgo: 40)],
      rivals: mockSeed['rivals']!
          .map((r) => rivalFromJson({...r, 'id': 'p'}))
          .take(1)
          .toList(),
      medals: const [],
    );
    expect(notices.single.kind, NoticeKind.expiring);
    expect(notices.single.body, contains('8 hours'));
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'quizarena',
    seed: mockSeed,
    app: (s) => QuizArenaApp(services: s),
  );
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('uses a lifeline, times out and advances', (tester) async {
    await launch(tester);
    await tester.open(find.text('Quick game'));
    await tester.tap(find.text('50:50  x3'));
    await tester.pump();
    expect(find.text('50:50  x2'), findsOneWidget);
    expect(find.byType(AnswerTile), findsNWidgets(2));
    for (var i = 0; i < 21; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Time is up'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Mixed 2/5'), findsOneWidget);
    await close(tester);
  });

  testWidgets('leaving the daily challenge ends the only attempt', (
    tester,
  ) async {
    await launch(tester);
    await tester.open(find.text('Play today'));
    await tester.tap(find.byTooltip('Leave game'));
    await settle(tester);
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(find.text('0/7'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Play today'), findsNothing);
    expect(find.text('See results'), findsOneWidget);
    await close(tester);
  });

  testWidgets('writes a quiz question and saves a draft', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Studio'));
    await settle(tester);
    await tester.tap(find.text('New quiz'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Tea time');
    await tester.open(find.text('Add'));
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Where does Darjeeling come from?');
    for (final (i, answer) in ['India', 'Kenya', 'Japan', 'Peru'].indexed) {
      await tester.enterText(fields.at(i + 1), answer);
    }
    await tester.tap(find.text('Save question'));
    await settle(tester);
    await tester.tap(find.text('Save draft'));
    await settle(tester);
    expect(find.text('Tea time'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    await close(tester);
  });
}
