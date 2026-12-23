import 'package:lingoleap/app.dart';
import 'package:lingoleap/data/mappers.dart';
import 'package:lingoleap/data/mock_seed.dart';
import 'package:lingoleap/domain/answer_check.dart';
import 'package:lingoleap/domain/exercise.dart';
import 'package:lingoleap/domain/learner.dart';
import 'package:lingoleap/domain/league.dart';
import 'package:lingoleap/domain/lesson.dart';
import 'package:lingoleap/domain/notice.dart';
import 'package:lingoleap/domain/planner.dart';
import 'package:lingoleap/domain/rewards.dart';
import 'package:lingoleap/domain/session.dart';
import 'package:lingoleap/domain/word.dart';
import 'package:lingoleap/domain/word_query.dart';
import 'package:lingoleap/presentation/cubits/session_cubit.dart';
import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'lingoleap',
    seed: mockSeed,
    app: (s) => LingoLeapApp(services: s),
  );

  // A Wednesday.
  final now = DateTime(2026, 3, 11, 15);
  final words = mockSeed['words']!.map(wordFromJson).toList();
  final lessons = mockSeed['lessons']!.map(lessonFromJson).toList();
  final units = mockSeed['units']!.map(unitFromJson).toList();

  Learner learner({
    int hearts = 5,
    int gems = 0,
    int freezes = 0,
    DateTime? since,
    Map<int, int> xpDaysAgo = const {},
  }) => Learner(
    id: 'me',
    hearts: hearts,
    heartsUpdatedAt: since ?? now,
    gems: gems,
    freezes: freezes,
    xpByDay: {
      for (final MapEntry(:key, :value) in xpDaysAgo.entries)
        dayBefore(now.dateOnly, key): value,
    },
  );

  group('course content', () {
    test('has a hundred words with unique ids and complete fields', () {
      expect(words, hasLength(100));
      expect(words.map((w) => w.id).toSet(), hasLength(100));
      for (final word in words) {
        expect(word.example, isNotEmpty, reason: word.spanish);
        expect(['', 'el', 'la'], contains(word.article));
      }
    });

    test('every word can be used in a gap exercise', () {
      final builder = ExerciseBuilder(vocabulary: words);
      for (final word in words) {
        expect(builder.gap(word), isNotNull, reason: word.spanish);
      }
    });

    test('every exercise accepts its own answer', () {
      final planner = StudyPlanner(
        words: words,
        memories: const [],
        log: const [],
      );
      for (final lesson in lessons) {
        for (final exercise in planner.lesson(lesson).exercises) {
          if (exercise.kind == ExerciseKind.match) continue;
          expect(exercise.grade(exercise.answer), Grade.exact);
          if (exercise.kind == ExerciseKind.choice ||
              exercise.kind == ExerciseKind.gap) {
            expect(exercise.options, hasLength(4));
            expect(exercise.options.toSet(), hasLength(4));
            expect(exercise.options, contains(exercise.answer));
          }
        }
      }
    });

    test('a word bank contains every word of the answer', () {
      final builder = ExerciseBuilder(vocabulary: words);
      for (final word in words) {
        final exercise = builder.wordBank(word);
        final bank = [...exercise.options];
        for (final token in normaliseAnswer(exercise.answer).split(' ')) {
          expect(bank.remove(token), isTrue, reason: '$token in $bank');
        }
      }
    });
  });

  group('answer grading', () {
    test('ignores case, spacing and punctuation', () {
      expect(
        gradeAnswer('  ¿dónde  está el BAÑO', '¿Dónde está el baño?'),
        Grade.exact,
      );
    });
    test('missing accents pass unless strict', () {
      expect(gradeAnswer('avion', 'avión'), Grade.accent);
      expect(gradeAnswer('avion', 'avión', strictAccents: true), Grade.wrong);
    });
    test('one typo is forgiven in longer words only', () {
      expect(gradeAnswer('manzna', 'manzana'), Grade.typo);
      expect(gradeAnswer('mamsana', 'manzana'), Grade.wrong);
      expect(gradeAnswer('gata', 'gato'), Grade.wrong);
      expect(gradeAnswer('', 'gato'), Grade.wrong);
    });
  });

  group('word memory', () {
    final fresh = WordMemory(id: 'w', dueAt: now);
    test('a new word is due again after one day', () {
      final next = fresh.review(wasCorrect: true, now: now);
      expect(next.stage, 1);
      expect(next.isDue(now), isFalse);
      expect(next.isDue(now.add(const Duration(days: 1))), isTrue);
    });
    test('cramming before the due date does not advance the stage', () {
      final once = fresh.review(wasCorrect: true, now: now);
      final twice = once.review(wasCorrect: true, now: now);
      expect(twice.stage, 1);
      expect(twice.dueAt, once.dueAt);
      expect(twice.correct, 2);
    });
    test('a mistake drops two stages, never below one', () {
      final strong = fresh.copyWith(stage: 5);
      expect(strong.review(wasCorrect: false, now: now).stage, 3);
      expect(fresh.review(wasCorrect: false, now: now).stage, 1);
      expect(strong.review(wasCorrect: false, now: now).isDue(now), isTrue);
    });
  });

  group('hearts', () {
    test('losing a heart keeps refill progress', () {
      final hurt = learner(
        hearts: 3,
        since: now.subtract(const Duration(minutes: 20)),
      ).loseHeart(now);
      expect(hurt.heartsAt(now), 2);
      expect(hurt.nextHeartIn(now), const Duration(minutes: 10));
    });
    test('refill starts when the first heart is lost and stops at five', () {
      final hurt = learner(
        since: now.subtract(const Duration(days: 2)),
      ).loseHeart(now);
      expect(hurt.nextHeartIn(now), heartRefill);
      expect(hurt.heartsAt(now.add(heartRefill)), 5);
      expect(hurt.heartsAt(now.add(const Duration(days: 1))), 5);
      expect(hurt.nextHeartIn(now.add(heartRefill)), isNull);
    });
  });

  group('streak', () {
    test('stays open until the end of today', () {
      expect(learner(xpDaysAgo: {1: 10, 2: 10}).streakAt(now), 2);
      expect(learner(xpDaysAgo: {2: 10}).streakAt(now), 0);
    });
    test('a freeze covers a missed day without counting it', () {
      final saved = learner(
        freezes: 1,
        xpDaysAgo: {2: 10, 3: 10},
      ).coverMissedDays(now);
      expect(saved.freezes, 0);
      expect(saved.streakAt(now), 2);
    });
    test('freezes are kept when they cannot save the streak', () {
      final lost = learner(freezes: 1, xpDaysAgo: {4: 10});
      expect(lost.coverMissedDays(now), lost);
    });
    test('longest streak survives a break', () {
      expect(learner(xpDaysAgo: {0: 5, 5: 5, 6: 5, 7: 5}).longestStreak, 3);
    });
  });

  group('shop and rewards', () {
    test('buying is blocked without gems or need', () {
      expect(
        learner(gems: 100).blockReason(ShopItem.hearts, now),
        'Hearts are full',
      );
      expect(
        learner(gems: 10).blockReason(ShopItem.freeze, now),
        'Need 70 more gems',
      );
      final buyer = learner(gems: 100, freezes: 1).buy(ShopItem.freeze, now);
      expect((buyer.gems, buyer.freezes), (20, 2));
      expect(buyer.buy(ShopItem.freeze, now), buyer);
    });
    test('a reward is collected once', () {
      final paid = learner().claim('quest:1', 10).claim('quest:1', 10);
      expect(paid.gems, 10);
    });
    test('three distinct quests rotate daily', () {
      final today = questsFor(now, learner(), const []);
      final tomorrow = questsFor(
        now.add(const Duration(days: 1)),
        learner(),
        const [],
      );
      expect(today.map((q) => q.goal).toSet(), hasLength(3));
      expect(today.first.goal, isNot(tomorrow.first.goal));
    });
    test('medal levels follow their tiers', () {
      const medal = MedalProgress(medal: Medal.streak, value: 7);
      expect(medal.level, 2);
      expect(medal.nextTier, 14);
      expect(medal.unclaimed(learner().claim('medal:streak:1', 20)), [2]);
    });
  });

  group('sessions', () {
    test('XP depends on kind, mistakes, repeats and boosts', () {
      int xp(SessionKind kind, {int mistakes = 0, bool repeated = false}) =>
          sessionXp(
            kind: kind,
            correct: 9,
            mistakes: mistakes,
            repeated: repeated,
          );
      expect(xp(SessionKind.lesson), 15);
      expect(xp(SessionKind.lesson, mistakes: 9), 10);
      expect(xp(SessionKind.lesson, repeated: true), 7);
      expect(xp(SessionKind.practice, repeated: true), 9);
      expect(
        sessionXp(
          kind: SessionKind.checkpoint,
          correct: 12,
          mistakes: 0,
          boosted: true,
        ),
        50,
      );
    });

    test('a missed exercise returns and counts once as a miss', () {
      final planner = StudyPlanner(
        words: words,
        memories: const [],
        log: const [],
      );
      final cubit = SessionCubit(
        planner.practiceWords('Test', words.take(2).toList()),
      );
      final first = cubit.state.queue.first;
      cubit
        ..toggle(first.options.indexWhere((o) => o != first.answer))
        ..check()
        ..next();
      expect(cubit.state.queue, hasLength(2));
      expect(cubit.state.queue.last, first);
      expect(cubit.state.missed, 1);
      expect(cubit.state.firstTry[words.first.id], isFalse);
      cubit.close();
    });

    test('a checkpoint fails after the fourth mistake', () {
      final unit = units.first;
      final plan = StudyPlanner(
        words: words,
        memories: const [],
        log: const [],
        includeTyping: false,
      ).checkpoint(unit, lessons.where((l) => l.unitId == unit.id).toList());
      expect(plan.exercises, hasLength(12));
      final cubit = SessionCubit(plan);
      for (var i = 0; i < 4; i++) {
        expect(cubit.hasFailed, isFalse);
        final exercise = cubit.state.queue.first;
        final wrong = exercise.options.indexWhere((o) => o != exercise.answer);
        cubit
          ..toggle(wrong)
          ..check();
        if (i < 3) cubit.next();
      }
      expect(cubit.hasFailed, isTrue);
      cubit.close();
    });
  });

  test('units open in order and a skipped unit unlocks the next', () {
    final start = CoursePath(lessons: lessons, completed: const {});
    expect(start.isUnitOpen('u1'), isTrue);
    expect(start.isUnitOpen('u2'), isFalse);
    expect(start.statusOf(lessons[1]), LessonStatus.locked);
    final skipped = CoursePath(
      lessons: lessons,
      completed: {for (final l in start.inUnit('u1')) l.id},
    );
    expect(skipped.isUnitDone('u1'), isTrue);
    expect(skipped.current?.unitId, 'u2');
  });

  test('league counts XP since Monday and favours the learner on ties', () {
    const rival = Rival(
      id: 'r',
      name: 'Ada',
      learning: 'Spanish',
      streak: 1,
      dailyXp: [10, 10, 10, 99, 0, 0, 0],
    );
    final me = learner(xpDaysAgo: {0: 10, 1: 10, 2: 10, 3: 500});
    expect(me.weekXp(now), 30);
    final table = standings(
      rivals: const [rival],
      myName: 'Me',
      myXp: 30,
      now: now,
    );
    expect(table.first.isMe, isTrue);
    expect(table.last.xp, 30);
    expect(leagueEnds(now), DateTime(2026, 3, 16));
  });

  test('word search ignores accents and combines with filters', () {
    final memories = [
      for (final word in words)
        WordMemory(
          id: word.id,
          dueAt: now,
          stage: 1,
          starred: word.id == 'w3-2',
        ),
    ];
    List<String> find(WordQuery query) => [
      for (final (word, _) in query.apply(words, memories, now)) word.spanish,
    ];
    expect(find(const WordQuery(text: 'pajaro')), ['pájaro']);
    expect(find(const WordQuery(filter: WordFilter.starred)), ['pájaro']);
    expect(
      find(const WordQuery(text: 'gato', filter: WordFilter.starred)),
      isEmpty,
    );
    expect(find(const WordQuery(sort: WordSort.alphabetical)).first, 'abuela');
  });

  test('inbox warns about an open streak and completed quests', () {
    final active = learner(xpDaysAgo: {1: 20});
    final notices = noticesFor(
      now: now,
      learner: active,
      memories: [WordMemory(id: 'w', dueAt: now, stage: 1)],
      quests: [Quest(goal: QuestGoal.sessions, day: now, progress: 2)],
      medals: const [],
      table: const [],
    );
    expect(notices.map((n) => n.kind), [
      NoticeKind.streak,
      NoticeKind.quest,
      NoticeKind.words,
    ]);
  });

  test('learner survives a round trip through JSON', () {
    final seeded = learnerFromJson(mockSeed['learners']!.first);
    expect(learnerFromJson(learnerToJson(seeded)), seeded);
    expect(seeded.streakAt(DateTime.now()), 13);
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'lingoleap',
    seed: mockSeed,
    app: (s) => LingoLeapApp(services: s),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('reading a story earns XP and appears in history', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Practise'));
    await settle(tester);
    await tester.open(find.text('Dos cafés'));
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.text('Next line'));
      await settle(tester);
    }
    for (final answer in ['With milk, no sugar', 'Tea', 'Her friend']) {
      await tester.open(find.text(answer));
    }
    await tester.tap(find.text('Finish story'));
    await settle(tester);
    expect(find.text('Story finished!'), findsOneWidget);
    expect(find.text('+12'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.open(find.text('History'));
    expect(find.text('Dos cafés'), findsOneWidget);
    await close(tester);
  });

  testWidgets('starring a word makes it appear under Starred', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Words'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'queso');
    await settle(tester);
    await tester.open(find.text('cheese'));
    await tester.tap(find.byTooltip('Star this word'));
    await settle(tester);
    expect(find.byTooltip('Remove star'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Starred').last);
    await settle(tester);
    expect(find.text('cheese'), findsOneWidget);
    await close(tester);
  });

  testWidgets('buying a freeze spends gems', (tester) async {
    await launch(tester);
    await tester.tap(find.byIcon(Icons.diamond_rounded).first);
    await settle(tester);
    expect(find.text('145'), findsWidgets);
    await tester.open(find.text('80'));
    expect(find.text('65'), findsWidgets);
    expect(find.text('You hold the maximum'), findsOneWidget);
    await close(tester);
  });
}
