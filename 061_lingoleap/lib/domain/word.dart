import 'package:lingoleap/core/core.dart';

/// A vocabulary item with an example sentence in both languages.
class Word extends Entity {
  const Word({
    required this.id,
    required this.lessonId,
    required this.spanish,
    required this.english,
    required this.article,
    required this.example,
    required this.exampleEnglish,
    this.note = '',
  });

  @override
  final String id;
  final String lessonId;
  final String spanish;
  final String english;

  /// `el`, `la` or empty when the word is not a noun.
  final String article;
  final String example;
  final String exampleEnglish;
  final String note;

  bool get isNoun => article.isNotEmpty;

  /// `el pan`, or the bare word when it takes no article.
  String get withArticle => isNoun ? '$article $spanish' : spanish;

  @override
  List<Object?> get props => [
    id,
    lessonId,
    spanish,
    english,
    article,
    example,
    exampleEnglish,
    note,
  ];
}

/// Learning stages, from never seen to long-term memory.
enum Strength {
  unseen('Not started'),
  learning('Learning'),
  familiar('Familiar'),
  strong('Strong'),
  mastered('Mastered');

  const Strength(this.label);

  final String label;
}

/// What the learner remembers about one word. The id equals the word id.
class WordMemory extends Entity {
  const WordMemory({
    required this.id,
    required this.dueAt,
    this.stage = 0,
    this.seen = 0,
    this.correct = 0,
    this.starred = false,
    this.note = '',
  });

  /// Days until the next review once a stage is reached.
  static const intervals = [0, 1, 3, 7, 16, 35];
  static const maxStage = 5;

  @override
  final String id;
  final DateTime dueAt;
  final int stage;
  final int seen;
  final int correct;
  final bool starred;
  final String note;

  double get accuracy => seen == 0 ? 0 : correct / seen;

  Strength get strength => switch (stage) {
    0 => Strength.unseen,
    1 || 2 => Strength.learning,
    3 => Strength.familiar,
    4 => Strength.strong,
    _ => Strength.mastered,
  };

  bool isDue(DateTime now) => stage > 0 && !dueAt.isAfter(now);

  /// Applies one answer. Correct answers only advance the stage when the word
  /// was new or due, so cramming cannot fake long-term memory. A mistake drops
  /// two stages and makes the word due again.
  WordMemory review({required bool wasCorrect, required DateTime now}) {
    if (!wasCorrect) {
      return copyWith(
        stage: (stage - 2).clamp(1, maxStage),
        dueAt: now,
        seen: seen + 1,
      );
    }
    final advances = stage == 0 || isDue(now);
    final next = advances ? (stage + 1).clamp(1, maxStage) : stage;
    return copyWith(
      stage: next,
      dueAt: advances ? now.add(Duration(days: intervals[next])) : dueAt,
      seen: seen + 1,
      correct: correct + 1,
    );
  }

  WordMemory copyWith({
    DateTime? dueAt,
    int? stage,
    int? seen,
    int? correct,
    bool? starred,
    String? note,
  }) => WordMemory(
    id: id,
    dueAt: dueAt ?? this.dueAt,
    stage: stage ?? this.stage,
    seen: seen ?? this.seen,
    correct: correct ?? this.correct,
    starred: starred ?? this.starred,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [id, dueAt, stage, seen, correct, starred, note];
}
