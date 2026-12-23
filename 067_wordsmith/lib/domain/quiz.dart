import 'dart:math';

import 'package:wordsmith/core/core.dart';

import 'word.dart';

enum QuizMode {
  meaning('Meanings', 'Match a definition to its word'),
  synonym('Synonyms', 'Choose the closest word'),
  gap('Fill the gap', 'Complete the sentence'),
  spelling('Spelling', 'Type the word from its definition');

  const QuizMode(this.label, this.description);
  final String label;
  final String description;

  /// Whether [word] has what this mode needs.
  bool supports(Word word) => switch (this) {
    synonym => word.synonyms.isNotEmpty,
    gap => findUse(word.example, word.term) != null,
    meaning || spelling => word.definition.isNotEmpty,
  };
}

class QuizQuestion {
  const QuizQuestion({
    required this.word,
    required this.prompt,
    this.options = const [],
  });

  final Word word;
  final String prompt;

  /// Empty when the answer is typed.
  final List<Word> options;
}

/// Builds up to [count] questions from [pool]. Wrong options are drawn from
/// [all], preferring the same part of speech, so short lists still get four.
List<QuizQuestion> buildQuiz(
  List<Word> pool,
  List<Word> all,
  Random random, {
  QuizMode mode = QuizMode.meaning,
  int count = 8,
}) {
  final picked = pool.where(mode.supports).toList()..shuffle(random);
  return [
    for (final word in picked.take(count))
      QuizQuestion(
        word: word,
        prompt: switch (mode) {
          QuizMode.meaning || QuizMode.spelling => word.definition,
          QuizMode.synonym =>
            word.synonyms[random.nextInt(word.synonyms.length)],
          QuizMode.gap => gapText(word),
        },
        options: mode == QuizMode.spelling
            ? const []
            : ([word, ..._distractors(word, all, random)]..shuffle(random)),
      ),
  ];
}

Iterable<Word> _distractors(Word word, List<Word> all, Random random) {
  final related = {word.term.toLowerCase(), ...word.synonyms};
  final others =
      all
          .where(
            (w) =>
                w.id != word.id &&
                !related.contains(w.term.toLowerCase()) &&
                !w.synonyms.any(related.contains),
          )
          .toList()
        ..shuffle(random)
        ..sort((a, b) {
          int far(Word w) => w.partOfSpeech == word.partOfSpeech ? 0 : 1;
          return far(a).compareTo(far(b));
        });
  return others.take(3);
}

/// The example sentence with the word replaced by a blank.
String gapText(Word word) {
  final use = findUse(word.example, word.term);
  return use == null
      ? word.example
      : word.example.replaceRange(use.start, use.end, '_______');
}

enum Spelling { exact, close, wrong }

/// Compares a typed answer. One wrong, missing or extra letter is [close].
Spelling checkSpelling(String typed, String term) {
  final a = typed.trim().toLowerCase();
  final b = term.trim().toLowerCase();
  if (a == b) return Spelling.exact;
  return a.length > 2 && _distance(a, b) == 1 ? Spelling.close : Spelling.wrong;
}

int _distance(String a, String b) {
  var row = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      next.add(
        min(
          min(next[j - 1], row[j]) + 1,
          row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
        ),
      );
    }
    row = next;
  }
  return row.last;
}

/// A finished quiz.
class QuizResult extends Entity {
  const QuizResult({
    required this.id,
    required this.at,
    required this.mode,
    required this.source,
    required this.total,
    required this.missedIds,
  });

  @override
  final String id;
  final DateTime at;
  final QuizMode mode;

  /// Where the words came from, for example a list name.
  final String source;
  final int total;
  final List<String> missedIds;

  int get score => total - missedIds.length;

  @override
  List<Object?> get props => [id, at, mode, source, total, missedIds];
}
