import 'dart:math';

import 'question.dart';

const maxStreakBonus = 5;

/// 100 for a correct answer and up to 100 for speed, multiplied by the
/// difficulty, plus 20 for each earlier hit in a row (five at most).
int answerPoints({
  required Difficulty difficulty,
  required int secondsLeft,
  required int secondsTotal,
  required int streak,
}) {
  final speed = secondsTotal == 0
      ? 0.0
      : (secondsLeft / secondsTotal).clamp(0.0, 1.0);
  return ((100 + 100 * speed) * difficulty.multiplier).round() +
      min(streak, maxStreakBonus) * 20;
}

/// Survival gets faster: two seconds less every three questions, never under
/// eight.
int survivalSeconds(int base, int index) =>
    max(min(8, base), base - index ~/ 3 * 2);

/// XP needed to reach [level]. Level 1 starts at zero.
int xpForLevel(int level) => 50 * level * (level - 1);

int levelFor(int xp) {
  var level = 1;
  while (xp >= xpForLevel(level + 1)) {
    level++;
  }
  return level;
}

/// Progress from the current level to the next, 0 to 1.
double levelProgress(int xp) {
  final level = levelFor(xp);
  final start = xpForLevel(level);
  return (xp - start) / (xpForLevel(level + 1) - start);
}

/// The same questions for everybody on [day]: [count] questions in random
/// order, spread over as many categories as possible.
List<Question> dailyQuestions(
  List<Question> bank,
  DateTime day, {
  int count = 7,
}) {
  final random = Random(day.year * 10000 + day.month * 100 + day.day);
  final pools = {
    for (final c in QuizCategory.values)
      c: bank.where((q) => q.category == c).toList()..shuffle(random),
  };
  final order = [...QuizCategory.values]..shuffle(random);
  return [
    for (var i = 0; i < count; i++)
      if (pools[order[i % order.length]] case final pool?
          when pool.length > i ~/ order.length)
        pool[i ~/ order.length],
  ];
}
