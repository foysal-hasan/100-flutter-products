import 'package:pageturner/core/core.dart';

/// A word collected while reading, learned with spaced repetition.
class Word extends Entity {
  const Word({
    required this.id,
    required this.meaning,
    required this.bookId,
    required this.sentence,
    required this.dueOn,
    required this.addedAt,
    this.box = 1,
  });

  /// Days until the next review, by box.
  static const intervals = [1, 2, 4, 9, 21];

  /// The word itself.
  @override
  final String id;
  final String meaning;
  final String bookId;
  final String sentence;

  /// 1 (new) to 5 (learned).
  final int box;
  final DateTime dueOn;
  final DateTime addedAt;

  bool get isLearned => box == intervals.length;

  bool isDue(DateTime now) => !dueOn.dateOnly.isAfter(now.dateOnly);

  /// A known word moves up one box; a forgotten one starts again and returns
  /// the same day.
  Word reviewed({required bool knewIt, required DateTime now}) {
    final next = knewIt ? (box + 1).clamp(1, intervals.length) : 1;
    final wait = knewIt ? intervals[next - 1] : 0;
    return _copy(
      box: next,
      dueOn: DateTime(now.year, now.month, now.day + wait),
    );
  }

  /// Keeps the box and returns on the next day.
  Word dueTomorrow(DateTime now) =>
      _copy(dueOn: DateTime(now.year, now.month, now.day + 1));

  Word withMeaning(String meaning) => _copy(meaning: meaning.trim());

  Word _copy({String? meaning, int? box, DateTime? dueOn}) => Word(
    id: id,
    meaning: meaning ?? this.meaning,
    bookId: bookId,
    sentence: sentence,
    addedAt: addedAt,
    box: box ?? this.box,
    dueOn: dueOn ?? this.dueOn,
  );

  @override
  List<Object?> get props => [
    id,
    meaning,
    bookId,
    sentence,
    box,
    dueOn,
    addedAt,
  ];
}

/// Words to practise now, weakest first.
List<Word> dueWords(List<Word> words, DateTime now) =>
    words.where((w) => w.isDue(now)).toList()..sort((a, b) {
      final byBox = a.box.compareTo(b.box);
      return byBox != 0 ? byBox : a.dueOn.compareTo(b.dueOn);
    });
