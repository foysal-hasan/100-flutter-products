import 'package:quizarena/core/core.dart';

enum QuizCategory {
  science('Science'),
  geography('Geography'),
  history('History'),
  arts('Arts'),
  sports('Sports'),
  technology('Technology');

  const QuizCategory(this.label);

  final String label;
}

enum Difficulty {
  easy('Easy', 1),
  medium('Medium', 1.25),
  hard('Hard', 1.5);

  const Difficulty(this.label, this.multiplier);

  final String label;
  final double multiplier;
}

class Question extends Entity {
  const Question({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.text,
    required this.options,
    required this.answer,
    this.explanation = '',
  });

  @override
  final String id;
  final QuizCategory category;
  final Difficulty difficulty;
  final String text;
  final List<String> options;

  /// Index into [options].
  final int answer;
  final String explanation;

  String get answerText => options[answer];

  /// Message for the first problem, or null when the question can be played.
  String? get problem {
    final filled = options.map((o) => o.trim().toLowerCase()).toList();
    if (text.trim().isEmpty) return 'Write the question';
    if (filled.any((o) => o.isEmpty)) return 'Fill in every answer';
    if (filled.toSet().length != filled.length) {
      return 'Two answers are the same';
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    category,
    difficulty,
    text,
    options,
    answer,
    explanation,
  ];
}
