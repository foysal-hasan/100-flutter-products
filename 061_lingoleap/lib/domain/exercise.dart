import 'dart:math';

import 'package:lingoleap/core/core.dart';

import 'answer_check.dart';
import 'word.dart';

enum ExerciseKind {
  choice('Choose the answer'),
  gap('Fill in the gap'),
  wordBank('Translate this sentence'),
  typed('Type it in Spanish'),
  match('Match the pairs');

  const ExerciseKind(this.instruction);

  final String instruction;
}

class Exercise extends Equatable {
  const Exercise({
    required this.kind,
    required this.wordIds,
    required this.prompt,
    this.answer = '',
    this.options = const [],
    this.pairs = const [],
    this.hint = '',
  });

  final ExerciseKind kind;

  /// Words whose memory is updated by this exercise.
  final List<String> wordIds;
  final String prompt;
  final String answer;
  final List<String> options;

  /// Spanish and English sides of a [ExerciseKind.match] exercise.
  final List<(String, String)> pairs;

  /// Translation shown under a gap sentence.
  final String hint;

  Grade grade(String response, {bool strictAccents = false}) =>
      kind == ExerciseKind.typed
      ? gradeAnswer(response, answer, strictAccents: strictAccents)
      : normaliseAnswer(response) == normaliseAnswer(answer)
      ? Grade.exact
      : Grade.wrong;

  @override
  List<Object?> get props => [
    kind,
    wordIds,
    prompt,
    answer,
    options,
    pairs,
    hint,
  ];
}

/// Builds exercises from vocabulary. The same [seed] gives the same session.
class ExerciseBuilder {
  ExerciseBuilder({
    required this.vocabulary,
    this.includeTyping = true,
    int seed = 0,
  }) : _random = Random(seed);

  /// Every word of the course, used for plausible wrong options.
  final List<Word> vocabulary;
  final bool includeTyping;
  final Random _random;

  /// A full lesson: recognise each word, match them, then use them.
  List<Exercise> lesson(List<Word> words) {
    if (words.isEmpty) return const [];
    return [
      for (final (i, word) in words.indexed) choice(word, toSpanish: i.isEven),
      if (words.length >= 3) match(words.take(4).toList()),
      for (final (i, word) in words.indexed)
        if (i.isEven) ?gap(word) else wordBank(word),
      if (includeTyping)
        for (final word in words.reversed.take(2)) typed(word),
    ];
  }

  /// One recall exercise per word, harder for better-known words.
  List<Exercise> practice(List<Word> words, int Function(Word word) stageOf) =>
      [
        for (final (i, word) in words.indexed)
          switch (stageOf(word)) {
            <= 1 => choice(word, toSpanish: i.isEven),
            2 => gap(word) ?? choice(word, toSpanish: true),
            3 => wordBank(word),
            _ => includeTyping ? typed(word) : wordBank(word),
          },
      ];

  Exercise choice(Word word, {required bool toSpanish}) {
    String side(Word w) => toSpanish ? w.withArticle : w.english;
    return Exercise(
      kind: ExerciseKind.choice,
      wordIds: [word.id],
      prompt: toSpanish
          ? 'How do you say "${word.english}"?'
          : 'What does "${word.withArticle}" mean?',
      answer: side(word),
      options: _options(word, side),
    );
  }

  /// Null when the example does not contain the word as written.
  Exercise? gap(Word word) {
    final pattern = RegExp(
      '(?<![a-záéíóúüñ])${RegExp.escape(word.spanish)}(?![a-záéíóúüñ])',
      caseSensitive: false,
    );
    if (!pattern.hasMatch(word.example)) return null;
    return Exercise(
      kind: ExerciseKind.gap,
      wordIds: [word.id],
      prompt: word.example.replaceFirst(pattern, '_____'),
      answer: word.spanish,
      options: _options(word, (w) => w.spanish),
      hint: word.exampleEnglish,
    );
  }

  Exercise wordBank(Word word) {
    final tokens = word.example
        .replaceAll(RegExp('[.!?¿¡,]'), '')
        .toLowerCase()
        .split(' ');
    final extras = [
      for (final other in _similar(word).take(8))
        if (!other.spanish.contains(' ') && !tokens.contains(other.spanish))
          other.spanish,
    ];
    return Exercise(
      kind: ExerciseKind.wordBank,
      wordIds: [word.id],
      prompt: word.exampleEnglish,
      answer: word.example,
      options: [...tokens, ...extras.take(3)]..shuffle(_random),
    );
  }

  Exercise typed(Word word) => Exercise(
    kind: ExerciseKind.typed,
    wordIds: [word.id],
    prompt: word.english,
    answer: word.spanish,
    hint: word.isNoun ? 'Without the article' : '',
  );

  Exercise match(List<Word> words) => Exercise(
    kind: ExerciseKind.match,
    wordIds: [for (final w in words) w.id],
    prompt: 'Tap a Spanish word, then its meaning',
    pairs: [for (final w in words) (w.spanish, w.english)],
  );

  List<String> _options(Word word, String Function(Word word) side) {
    final wrong = <String>{};
    for (final other in _similar(word)) {
      if (side(other) != side(word) && other.english != word.english) {
        wrong.add(side(other));
      }
      if (wrong.length == 3) break;
    }
    return [side(word), ...wrong]..shuffle(_random);
  }

  /// Other words, those from the same lesson and word class first.
  List<Word> _similar(Word word) {
    int distance(Word w) =>
        (w.lessonId == word.lessonId ? 0 : 2) +
        (w.isNoun == word.isNoun ? 0 : 1);
    final others = vocabulary.where((w) => w.id != word.id).toList()
      ..shuffle(_random);
    return [
      for (var d = 0; d <= 3; d++) ...others.where((w) => distance(w) == d),
    ];
  }
}
