import 'package:codekata/core/core.dart';

import 'runtime/values.dart';

enum Difficulty {
  warmUp('8 kyu', 10),
  basic('7 kyu', 20),
  medium('6 kyu', 40),
  hard('5 kyu', 70);

  const Difficulty(this.label, this.points);
  final String label;

  /// Earned the first time a challenge is solved.
  final int points;
}

class TestCase extends Equatable {
  const TestCase(this.arguments, this.expected, {this.isHidden = false});

  /// JSON values passed to the function.
  final List<Object?> arguments;
  final Object? expected;

  /// Hidden cases show only whether they passed.
  final bool isHidden;

  /// `add(1, 2)`
  String call(String function) =>
      '$function(${arguments.map((a) => inspect(fromJsonValue(a))).join(', ')})';

  String get expectedText => inspect(fromJsonValue(expected));

  @override
  List<Object?> get props => [arguments, expected, isHidden];
}

/// A function to write, checked by running tests.
class Challenge extends Entity {
  const Challenge({
    required this.id,
    required this.title,
    required this.topic,
    required this.difficulty,
    required this.description,
    required this.functionName,
    required this.starter,
    required this.tests,
    required this.hints,
    required this.solution,
    required this.lesson,
  });

  @override
  final String id;
  final String title;
  final String topic;
  final Difficulty difficulty;
  final String description;
  final String functionName;
  final String starter;
  final List<TestCase> tests;

  /// From a gentle nudge to nearly the answer.
  final List<String> hints;
  final String solution;

  /// What to take away from the reference solution.
  final String lesson;

  @override
  List<Object?> get props => [id, title, topic, difficulty, starter, tests];
}

/// The learner's work on one challenge; [id] is the challenge id.
class Attempt extends Entity {
  const Attempt({
    required this.id,
    required this.code,
    required this.updatedAt,
    this.runs = 0,
    this.hintsUsed = 0,
    this.sawSolution = false,
    this.solvedAt,
  });

  @override
  final String id;
  final String code;
  final DateTime updatedAt;
  final int runs;
  final int hintsUsed;
  final bool sawSolution;
  final DateTime? solvedAt;

  bool get isSolved => solvedAt != null;

  Attempt copyWith({
    String? code,
    DateTime? updatedAt,
    int? runs,
    int? hintsUsed,
    bool? sawSolution,
    DateTime? solvedAt,
  }) => Attempt(
    id: id,
    code: code ?? this.code,
    updatedAt: updatedAt ?? this.updatedAt,
    runs: runs ?? this.runs,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    sawSolution: sawSolution ?? this.sawSolution,
    solvedAt: solvedAt ?? this.solvedAt,
  );

  @override
  List<Object?> get props => [
    id,
    code,
    updatedAt,
    runs,
    hintsUsed,
    sawSolution,
    solvedAt,
  ];
}

/// Points for a solved challenge: each hint costs a fifth, and nothing is
/// earned after reading the solution first.
int pointsFor(Challenge challenge, Attempt? attempt) {
  if (attempt == null || !attempt.isSolved || attempt.sawSolution) return 0;
  final share = (5 - attempt.hintsUsed).clamp(2, 5);
  return challenge.difficulty.points * share ~/ 5;
}
