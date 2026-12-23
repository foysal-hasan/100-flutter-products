import 'package:mathsprint/core/core.dart';

import 'skill.dart';

enum RunKind {
  sprint('Sprint', 'As many as you can against the clock'),
  marathon('Marathon', '20 problems as fast as you can'),
  survival('One strike', 'The first mistake ends the run'),
  practice('Practice', 'No clock, missed problems return'),
  daily('Daily set', 'The same 20 problems for everyone'),
  custom('Custom', 'Your own mix');

  const RunKind(this.label, this.description);

  final String label;
  final String description;

  /// Whether finished runs can set a personal best.
  bool get isRanked => this == sprint || this == marathon || this == survival;
}

class Answer extends Equatable {
  const Answer({required this.problem, required this.given, required this.ms});

  final Problem problem;
  final int given;

  /// Time taken for this answer.
  final int ms;

  bool get isCorrect => given == problem.answer;

  @override
  List<Object?> get props => [problem, given, ms];
}

/// One finished run of a player.
class Run extends Entity {
  const Run({
    required this.id,
    required this.playerId,
    required this.kind,
    required this.title,
    required this.level,
    required this.at,
    required this.ms,
    required this.answers,
    this.skill,
    this.limitSeconds = 0,
  });

  @override
  final String id;
  final String playerId;
  final RunKind kind;
  final String title;

  /// Null for mixed runs.
  final Skill? skill;
  final int level;
  final DateTime at;

  /// Total time.
  final int ms;

  /// Clock of a sprint, zero without a limit.
  final int limitSeconds;
  final List<Answer> answers;

  int get correct => answers.where((a) => a.isCorrect).length;
  int get wrong => answers.length - correct;
  double get accuracy => answers.isEmpty ? 0 : correct / answers.length;
  bool get isPerfect => answers.length >= 10 && wrong == 0;

  /// Average time of an answer in seconds.
  double get secondsPerAnswer => answers.isEmpty
      ? 0
      : answers.fold(0, (sum, a) => sum + a.ms) / answers.length / 1000;

  /// Harder levels are worth more: 10 points at level 1, 24 at level 8.
  int get score => correct * pointsPerAnswer(level);

  int get bestStreak {
    var best = 0;
    var current = 0;
    for (final answer in answers) {
      current = answer.isCorrect ? current + 1 : 0;
      if (current > best) best = current;
    }
    return best;
  }

  /// Right answers given within the first [ms] milliseconds.
  int correctAfter(int ms) {
    var elapsed = 0;
    var count = 0;
    for (final answer in answers) {
      elapsed += answer.ms;
      if (elapsed > ms) break;
      if (answer.isCorrect) count++;
    }
    return count;
  }

  /// Runs that can be compared fairly.
  bool isComparable(Run other) =>
      kind == other.kind &&
      skill == other.skill &&
      level == other.level &&
      limitSeconds == other.limitSeconds;

  /// Whether this run beats [other]. A marathon is won by time, with five
  /// seconds added for each mistake; everything else by score.
  bool beats(Run other) => kind == RunKind.marathon
      ? marathonMs < other.marathonMs
      : score > other.score;

  int get marathonMs => ms + wrong * 5000;

  @override
  List<Object?> get props => [
    id,
    playerId,
    kind,
    title,
    skill,
    level,
    at,
    ms,
    limitSeconds,
    answers,
  ];
}

int pointsPerAnswer(int level) => 8 + level * 2;

/// The best comparable run, or null when this would be the first.
Run? bestRun(
  Iterable<Run> runs, {
  required RunKind kind,
  required Skill? skill,
  required int level,
  required int limitSeconds,
}) {
  Run? best;
  for (final run in runs) {
    if (run.kind != kind ||
        run.skill != skill ||
        run.level != level ||
        run.limitSeconds != limitSeconds) {
      continue;
    }
    if (best == null || run.beats(best)) best = run;
  }
  return best;
}
