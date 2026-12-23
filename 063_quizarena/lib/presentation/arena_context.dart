import 'dart:math';

import 'package:quizarena/core/core.dart';

import '../domain/career.dart';
import '../domain/duel.dart';
import '../domain/game_record.dart';
import '../domain/notice.dart';
import '../domain/player.dart';
import '../domain/question.dart';
import '../domain/quiz.dart';
import '../domain/ranking.dart';
import '../domain/scoring.dart';
import 'cubits/game_cubit.dart';
import 'cubits/player_cubit.dart';
import 'cubits/prefs_cubit.dart';
import 'pages/game_page.dart';

/// Derived data. `watch` members rebuild the caller; call them in build.
extension ArenaContext on BuildContext {
  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  List<T> readAll<T extends Entity>() => read<CollectionCubit<T>>().items;

  Player get watchPlayer => watch<PlayerCubit>().player;

  String get userName => read<AccountCubit>().state.user?.name ?? 'You';

  Career get watchCareer => Career(watchAll<GameRecord>(), {
    for (final q in watchAll<Question>()) q.id: q,
  });

  List<MedalProgress> get watchMedals => medalsFor(
    watchCareer,
    watchAll<Duel>(),
    watchAll<Quiz>(),
    userName,
    DateTime.now(),
  );

  List<Rank> watchRanks(RankScope scope, {bool friendsOnly = false}) {
    final career = watchCareer;
    final now = DateTime.now();
    return rankPlayers(
      rivals: watchAll<Rival>(),
      myName: watch<AccountCubit>().state.user?.name ?? 'You',
      myPoints: scope == RankScope.week
          ? career.weekPoints(now)
          : career.totalPoints,
      scope: scope,
      now: now,
      friendsOnly: friendsOnly,
    );
  }

  List<Notice> get watchNotices => noticesFor(
    now: DateTime.now(),
    career: watchCareer,
    player: watchPlayer,
    duels: watchAll<Duel>(),
    rivals: watchAll<Rival>(),
    medals: watchMedals,
  );

  /// Question from the bank or from any quiz.
  Question? findQuestion(String id) =>
      read<CollectionCubit<Question>>().byId(id) ??
      readAll<Quiz>()
          .expand((q) => q.questions)
          .where((q) => q.id == id)
          .firstOrNull;
}

/// Entry points into a game.
extension StartGame on BuildContext {
  GamePrefs get _prefs => read<PrefsCubit>().state;

  void playQuick({QuizCategory? category, Difficulty? difficulty}) {
    final pool =
        readAll<Question>()
            .where((q) => category == null || q.category == category)
            .where((q) => difficulty == null || q.difficulty == difficulty)
            .toList()
          ..shuffle();
    _play(
      GameConfig(
        mode: GameMode.quick,
        label: category?.label ?? 'Mixed',
        category: category,
        questions: pool.take(_prefs.roundLength).toList(),
        seconds: _prefs.seconds,
      ),
    );
  }

  void playSurvival() => _play(
    GameConfig(
      mode: GameMode.survival,
      label: 'Survival',
      questions: readAll<Question>().toList()..shuffle(),
      seconds: _prefs.seconds,
    ),
  );

  void playDaily() => _play(
    GameConfig(
      mode: GameMode.daily,
      label: 'Daily challenge',
      questions: dailyQuestions(readAll<Question>(), DateTime.now()),
      seconds: 20,
    ),
  );

  void playQuiz(Quiz quiz) => _play(
    GameConfig(
      mode: GameMode.custom,
      label: quiz.title,
      category: quiz.category,
      questions: quiz.questions,
      seconds: _prefs.seconds,
      refId: quiz.id,
    ),
  );

  void playQuestions(String label, List<Question> questions) => _play(
    GameConfig(
      mode: GameMode.practice,
      label: label,
      questions: ([...questions]..shuffle()).take(10).toList(),
      seconds: _prefs.seconds,
    ),
  );

  void playDuel(Duel duel) {
    final questions = [for (final id in duel.questionIds) ?findQuestion(id)];
    _play(
      GameConfig(
        mode: GameMode.duel,
        label: 'Duel',
        category: duel.category,
        questions: questions,
        seconds: 20,
        refId: duel.id,
      ),
    );
  }

  /// Creates a duel; the opponent answers after the player has finished.
  Duel createDuel(Rival opponent, QuizCategory? category) {
    final now = DateTime.now();
    final questions =
        (readAll<Question>()
                .where((q) => category == null || q.category == category)
                .toList()
              ..shuffle())
            .take(Duel.length)
            .toList();
    final duel = Duel(
      id: newId(),
      opponentId: opponent.id,
      category: category,
      questionIds: [for (final q in questions) q.id],
      createdAt: now,
      theirPoints: simulateOpponent(
        questions,
        skill: opponent.skill,
        seed: Random().nextInt(1 << 30),
      ),
      repliesAt: now.add(Duel.duration),
    );
    read<CollectionCubit<Duel>>().add(duel);
    return duel;
  }

  void _play(GameConfig config) {
    if (config.questions.isEmpty) {
      toast('There are no questions for this choice.');
      return;
    }
    push<void>(GamePage(config: config));
  }
}
