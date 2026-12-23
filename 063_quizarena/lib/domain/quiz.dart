import 'dart:convert';

import 'package:quizarena/core/core.dart';

import 'question.dart';

const minQuizQuestions = 3;
const maxQuizQuestions = 20;

/// A quiz written by a player.
class Quiz extends Entity {
  const Quiz({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.createdAt,
    this.description = '',
    this.questions = const [],
  });

  @override
  final String id;
  final String title;
  final String description;
  final QuizCategory category;
  final String author;
  final DateTime createdAt;
  final List<Question> questions;

  bool get isPlayable => questions.length >= minQuizQuestions;

  Quiz copyWith({
    String? title,
    String? description,
    QuizCategory? category,
    List<Question>? questions,
  }) => Quiz(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    author: author,
    createdAt: createdAt,
    questions: questions ?? this.questions,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    author,
    createdAt,
    questions,
  ];
}

/// Text code that carries a whole quiz, so it can be shared in any chat.
abstract final class QuizCode {
  static const _prefix = 'QA1.';

  static String encode(Quiz quiz) =>
      _prefix +
      base64Url.encode(
        utf8.encode(
          jsonEncode([
            quiz.title,
            quiz.description,
            quiz.category.index,
            quiz.author,
            for (final q in quiz.questions)
              [q.text, q.options, q.answer, q.explanation, q.difficulty.index],
          ]),
        ),
      );

  /// Rebuilds a quiz with new ids, or returns null for an invalid code.
  static Quiz? decode(String code, {required DateTime now}) {
    final text = code.trim();
    if (!text.startsWith(_prefix)) return null;
    try {
      final data =
          jsonDecode(
                utf8.decode(base64Url.decode(text.substring(_prefix.length))),
              )
              as List<dynamic>;
      final [title, about, category, author, ...items] = data;
      final group = QuizCategory.values[category as int];
      final questions = [
        for (final item in items.cast<List<dynamic>>())
          Question(
            id: newId(),
            category: group,
            difficulty: Difficulty.values[item[4] as int],
            text: item[0] as String,
            options: (item[1] as List<dynamic>).cast<String>(),
            answer: item[2] as int,
            explanation: item[3] as String,
          ),
      ];
      final isSound =
          questions.length <= maxQuizQuestions &&
          questions.every(
            (q) =>
                q.problem == null &&
                q.options.length == 4 &&
                q.answer >= 0 &&
                q.answer < 4,
          );
      return isSound
          ? Quiz(
              id: newId(),
              title: title as String,
              description: about as String,
              category: group,
              author: author as String,
              createdAt: now,
              questions: questions,
            )
          : null;
    } on Object {
      // Codes come from other people, so any malformed input is just invalid.
      return null;
    }
  }
}
