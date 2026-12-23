import 'package:lingoleap/core/core.dart';

import 'exercise.dart';

enum SessionKind {
  lesson('Lesson'),
  practice('Practice'),
  checkpoint('Checkpoint'),
  story('Story');

  const SessionKind(this.label);

  final String label;
}

/// Mistakes allowed when testing out of a unit.
const checkpointMistakes = 3;

/// A planned set of exercises.
class SessionPlan extends Equatable {
  const SessionPlan({
    required this.kind,
    required this.refId,
    required this.title,
    required this.exercises,
  });

  final SessionKind kind;

  /// Lesson or unit id; empty for practice.
  final String refId;
  final String title;
  final List<Exercise> exercises;

  bool get costsHearts => kind == SessionKind.lesson;

  @override
  List<Object?> get props => [kind, refId, title, exercises];
}

class Mistake extends Equatable {
  const Mistake({
    required this.prompt,
    required this.response,
    required this.answer,
    this.wordId = '',
  });

  final String prompt;
  final String response;
  final String answer;
  final String wordId;

  @override
  List<Object?> get props => [prompt, response, answer, wordId];
}

/// A finished session, kept as history.
class SessionRecord extends Entity {
  const SessionRecord({
    required this.id,
    required this.kind,
    required this.refId,
    required this.title,
    required this.at,
    required this.xp,
    required this.correct,
    required this.total,
    required this.seconds,
    this.mistakes = const [],
  });

  @override
  final String id;
  final SessionKind kind;
  final String refId;
  final String title;
  final DateTime at;
  final int xp;

  /// Exercises answered correctly at the first attempt.
  final int correct;
  final int total;
  final int seconds;
  final List<Mistake> mistakes;

  bool get isPerfect => total > 0 && correct == total;
  double get accuracy => total == 0 ? 0 : correct / total;

  @override
  List<Object?> get props => [
    id,
    kind,
    refId,
    title,
    at,
    xp,
    correct,
    total,
    seconds,
    mistakes,
  ];
}

/// XP of a finished session. Lessons give 10 plus a bonus of up to 5 that
/// shrinks with each mistake; practice gives 1 per first-try answer, 5 to 15.
int sessionXp({
  required SessionKind kind,
  required int correct,
  required int mistakes,
  bool repeated = false,
  bool boosted = false,
}) {
  final base = switch (kind) {
    SessionKind.lesson => 10 + (5 - mistakes).clamp(0, 5),
    SessionKind.practice => correct.clamp(5, 15),
    SessionKind.checkpoint => 25,
    SessionKind.story => 12,
  };
  final earned = repeated && kind != SessionKind.practice ? base ~/ 2 : base;
  return boosted ? earned * 2 : earned;
}
