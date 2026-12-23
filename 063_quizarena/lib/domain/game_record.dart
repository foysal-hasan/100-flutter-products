import 'package:quizarena/core/core.dart';

import 'question.dart';

enum GameMode {
  quick('Quick game'),
  daily('Daily challenge'),
  survival('Survival'),
  duel('Duel'),
  custom('Your quiz'),
  practice('Practice');

  const GameMode(this.label);

  final String label;

  /// Fair modes do not allow lifelines.
  bool get allowsLifelines =>
      this == quick || this == survival || this == practice;
}

/// One answer in a finished game. [picked] is null after a timeout or skip.
class GivenAnswer extends Equatable {
  const GivenAnswer({
    required this.questionId,
    required this.picked,
    required this.isCorrect,
    required this.points,
  });

  final String questionId;
  final int? picked;
  final bool isCorrect;
  final int points;

  @override
  List<Object?> get props => [questionId, picked, isCorrect, points];
}

/// A finished game of the signed-in player.
class GameRecord extends Entity {
  const GameRecord({
    required this.id,
    required this.mode,
    required this.label,
    required this.playedAt,
    required this.seconds,
    required this.answers,
    this.category,
    this.refId = '',
  });

  @override
  final String id;
  final GameMode mode;
  final String label;

  /// Null for mixed rounds.
  final QuizCategory? category;

  /// Duel or quiz id.
  final String refId;
  final DateTime playedAt;
  final int seconds;
  final List<GivenAnswer> answers;

  int get points => answers.fold(0, (sum, a) => sum + a.points);
  int get correct => answers.where((a) => a.isCorrect).length;
  int get total => answers.length;
  double get accuracy => total == 0 ? 0 : correct / total;
  bool get isPerfect => total >= 5 && correct == total;

  int get bestStreak {
    var best = 0;
    var run = 0;
    for (final answer in answers) {
      run = answer.isCorrect ? run + 1 : 0;
      if (run > best) best = run;
    }
    return best;
  }

  /// XP and coins paid out. Practice repeats known questions and pays nothing.
  int get xp => mode == GameMode.practice ? 0 : (points / 10).round();
  int get coins => switch (mode) {
    GameMode.practice || GameMode.custom => 0,
    GameMode.daily => correct * 2 + 20,
    _ => correct * 2 + (isPerfect ? 10 : 0),
  };

  @override
  List<Object?> get props => [
    id,
    mode,
    label,
    category,
    refId,
    playedAt,
    seconds,
    answers,
  ];
}
