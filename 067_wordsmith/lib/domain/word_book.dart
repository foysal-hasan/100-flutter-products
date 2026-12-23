import 'progress.dart';
import 'quiz.dart';
import 'review.dart';
import 'sentence.dart';
import 'word.dart';

/// Read-only snapshot joining the dictionary with the reader's progress.
class WordBook {
  WordBook({
    required this.now,
    this.words = const [],
    this.roots = const [],
    this.lists = const [],
    Iterable<Review> reviews = const [],
    this.days = const [],
    this.sentences = const [],
    this.results = const [],
  }) : reviews = {for (final r in reviews) r.id: r};

  final DateTime now;
  final List<Word> words;
  final List<Root> roots;
  final List<WordList> lists;
  final Map<String, Review> reviews;
  final List<StudyDay> days;
  final List<Sentence> sentences;
  final List<QuizResult> results;

  late final Map<String, Word> _byId = {for (final w in words) w.id: w};

  Word? word(String id) => _byId[id];

  Root? root(String id) => roots.where((r) => r.id == id).firstOrNull;

  Strength strengthOf(String wordId) =>
      reviews[wordId]?.strength ?? Strength.fresh;

  int countOf(Strength strength) =>
      words.where((w) => strengthOf(w.id) == strength).length;

  List<Word> familyOf(String rootId) =>
      words.where((w) => w.rootIds.contains(rootId)).toList()
        ..sort((a, b) => a.term.compareTo(b.term));

  /// Words in the dictionary listed as synonyms, for cross references.
  Word? entryFor(String term) => words
      .where((w) => w.term.toLowerCase() == term.toLowerCase())
      .firstOrNull;

  /// Words forgotten at least once or missed in a recent quiz, and not
  /// mastered since.
  List<Word> get tricky {
    final missed = {for (final r in results.take(5)) ...r.missedIds};
    return words
        .where(
          (w) =>
              strengthOf(w.id) != Strength.mastered &&
              ((reviews[w.id]?.lapses ?? 0) > 0 || missed.contains(w.id)),
        )
        .toList();
  }

  int get answersToday => days
      .where((d) => d.id == StudyDay.idOf(now))
      .fold(0, (sum, d) => sum + d.answers);
}
