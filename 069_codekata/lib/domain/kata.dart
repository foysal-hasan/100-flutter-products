import 'dart:math';

import 'package:codekata/core/core.dart';

/// A multiple-choice question about a snippet.
class Kata extends Entity {
  const Kata({
    required this.id,
    required this.track,
    required this.topic,
    required this.prompt,
    required this.code,
    required this.options,
    required this.explanation,
  });

  @override
  final String id;
  final String track;
  final String topic;
  final String prompt;
  final String code;

  /// The first one is right. Use [shuffled] for display.
  final List<String> options;
  final String explanation;

  String get answer => options.first;

  List<String> shuffled(Random random) => [...options]..shuffle(random);

  @override
  List<Object?> get props => [id, track, topic, prompt, code, options];
}

/// What the learner remembers about a question; [id] is the question id.
class Recall extends Entity {
  const Recall({
    required this.id,
    required this.due,
    this.box = 0,
    this.seen = 0,
    this.correct = 0,
    this.isStarred = false,
    this.note = '',
  });

  @override
  final String id;
  final DateTime due;

  /// Rises with every correct answer and falls to zero with a mistake.
  final int box;
  final int seen;
  final int correct;
  final bool isStarred;
  final String note;

  /// Days to wait in each box.
  static const waits = [0, 1, 3, 7, 14, 30];

  bool isDue(DateTime now) => seen > 0 && !due.dateOnly.isAfter(now.dateOnly);
  bool get isKnown => box >= 3;

  Recall answered({required bool correctly, required DateTime now}) {
    // Repeating a question before it is due does not move it up.
    final next = !correctly
        ? 0
        : seen == 0 || isDue(now)
        ? min(box + 1, waits.length - 1)
        : box;
    return Recall(
      id: id,
      due: correctly && next == box && !isDue(now)
          ? due
          : DateTime(now.year, now.month, now.day + waits[next]),
      box: next,
      seen: seen + 1,
      correct: correct + (correctly ? 1 : 0),
      isStarred: isStarred,
      note: note,
    );
  }

  Recall copyWith({bool? isStarred, String? note}) => Recall(
    id: id,
    due: due,
    box: box,
    seen: seen,
    correct: correct,
    isStarred: isStarred ?? this.isStarred,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [id, due, box, seen, correct, isStarred, note];
}

/// A note on a topic with a snippet that runs in the playground.
class Concept extends Entity {
  const Concept({
    required this.id,
    required this.title,
    required this.summary,
    required this.code,
    required this.points,
  });

  @override
  final String id;

  /// Matches the topic of questions and challenges.
  final String title;
  final String summary;
  final String code;
  final List<String> points;

  @override
  List<Object?> get props => [id, title, summary, code, points];
}

/// Code saved from the playground.
class Snippet extends Entity {
  const Snippet({
    required this.id,
    required this.title,
    required this.code,
    required this.updatedAt,
  });

  @override
  final String id;
  final String title;
  final String code;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, title, code, updatedAt];
}
