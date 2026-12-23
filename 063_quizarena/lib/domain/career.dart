import 'package:quizarena/core/core.dart';

import 'duel.dart';
import 'game_record.dart';
import 'player.dart';
import 'question.dart';
import 'quiz.dart';
import 'scoring.dart';

DateTime daysBefore(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

/// Results per category.
class CategoryStats extends Equatable {
  const CategoryStats({
    required this.category,
    required this.answered,
    required this.correct,
    required this.xp,
  });

  final QuizCategory category;
  final int answered;
  final int correct;
  final int xp;

  double get accuracy => answered == 0 ? 0 : correct / answered;
  int get level => levelFor(xp);

  @override
  List<Object?> get props => [category, answered, correct, xp];
}

/// Everything derived from finished games.
class Career {
  Career(this.games, this.questions);

  final List<GameRecord> games;

  /// Question lookup, used to split mixed rounds by category.
  final Map<String, Question> questions;

  int get xp => games.fold(0, (sum, g) => sum + g.xp);
  int get level => levelFor(xp);
  int get answered => games.fold(0, (sum, g) => sum + g.total);
  int get correct => games.fold(0, (sum, g) => sum + g.correct);
  double get accuracy => answered == 0 ? 0 : correct / answered;

  Iterable<GameRecord> _ranked() => games.where(
    (g) => g.mode != GameMode.practice && g.mode != GameMode.custom,
  );

  /// Ranked points since Monday.
  int weekPoints(DateTime now) {
    final monday = daysBefore(now, now.weekday - 1);
    return _ranked()
        .where((g) => !g.playedAt.isBefore(monday))
        .fold(0, (sum, g) => sum + g.points);
  }

  int get totalPoints => _ranked().fold(0, (sum, g) => sum + g.points);

  CategoryStats statsOf(QuizCategory category) {
    final answers = [
      for (final game in games)
        for (final answer in game.answers)
          if (questions[answer.questionId]?.category == category)
            (answer, game.mode),
    ];
    return CategoryStats(
      category: category,
      answered: answers.length,
      correct: answers.where((a) => a.$1.isCorrect).length,
      xp: answers
          .where((a) => a.$2 != GameMode.practice)
          .fold(0, (sum, a) => sum + (a.$1.points / 10).round()),
    );
  }

  GameRecord? dailyOn(DateTime day) => games
      .where((g) => g.mode == GameMode.daily && g.playedAt.isSameDay(day))
      .firstOrNull;

  /// Consecutive daily challenges ending today, or yesterday if today is open.
  int dailyStreak(DateTime now) {
    var day = now.dateOnly;
    if (dailyOn(day) == null) day = daysBefore(day, 1);
    var count = 0;
    while (dailyOn(day) != null) {
      count++;
      day = daysBefore(day, 1);
    }
    return count;
  }

  /// Most questions answered right in one survival run.
  int get survivalBest => games
      .where((g) => g.mode == GameMode.survival)
      .fold(0, (best, g) => g.correct > best ? g.correct : best);

  /// Latest answer per question was wrong.
  List<String> get openMistakes {
    final latest = <String, bool>{};
    final ordered = [...games]
      ..sort((a, b) => a.playedAt.compareTo(b.playedAt));
    for (final game in ordered) {
      for (final answer in game.answers) {
        latest[answer.questionId] = answer.isCorrect;
      }
    }
    return [
      for (final MapEntry(:key, :value) in latest.entries)
        if (!value && questions.containsKey(key)) key,
    ];
  }
}

enum Medal {
  brain('Quiz brain', 'Right answers', [25, 100, 250]),
  flawless('Flawless', 'Rounds without a mistake', [1, 5, 15]),
  loyal('Daily regular', 'Daily challenges in a row', [3, 7, 21]),
  survivor('Survivor', 'Right answers in one survival run', [8, 15, 30]),
  duellist('Duellist', 'Duels won', [1, 5, 20]),
  author('Quiz author', 'Playable quizzes written', [1, 3, 10]);

  const Medal(this.title, this.description, this.tiers);

  final String title;
  final String description;
  final List<int> tiers;
}

class MedalProgress extends Equatable {
  const MedalProgress({required this.medal, required this.value});

  static const coinsPerTier = 50;

  final Medal medal;
  final int value;

  int get level => medal.tiers.where((t) => value >= t).length;
  bool get isMaxed => level == medal.tiers.length;
  int get target => isMaxed ? medal.tiers.last : medal.tiers[level];
  double get ratio => (value / target).clamp(0.0, 1.0);

  String rewardId(int level) => '${medal.name}:$level';

  int? unclaimedLevel(Player player) {
    for (var i = 1; i <= level; i++) {
      if (!player.claimed.contains(rewardId(i))) return i;
    }
    return null;
  }

  @override
  List<Object?> get props => [medal, value];
}

List<MedalProgress> medalsFor(
  Career career,
  List<Duel> duels,
  List<Quiz> quizzes,
  String userName,
  DateTime now,
) => [
  for (final medal in Medal.values)
    MedalProgress(
      medal: medal,
      value: switch (medal) {
        Medal.brain => career.correct,
        Medal.flawless => career.games.where((g) => g.isPerfect).length,
        Medal.loyal => career.dailyStreak(now),
        Medal.survivor => career.survivalBest,
        Medal.duellist => headToHead(duels, now).won,
        Medal.author =>
          quizzes.where((q) => q.author == userName && q.isPlayable).length,
      },
    ),
];
