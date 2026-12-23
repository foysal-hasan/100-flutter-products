import 'package:wordsmith/core/core.dart';

/// Difficulty on the CEFR scale used by language schools.
enum WordLevel {
  b2('B2', 'Upper intermediate'),
  c1('C1', 'Advanced'),
  c2('C2', 'Proficient');

  const WordLevel(this.label, this.description);
  final String label;
  final String description;
}

class Word extends Entity {
  const Word({
    required this.id,
    required this.term,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    required this.origin,
    this.level = WordLevel.c1,
    this.synonyms = const [],
    this.antonyms = const [],
    this.rootIds = const [],
    this.isCustom = false,
  });

  @override
  final String id;
  final String term;

  /// Respelling with the stressed syllable in capitals.
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final String origin;
  final WordLevel level;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> rootIds;

  /// Added by the reader, so it can be edited and deleted.
  final bool isCustom;

  static const partsOfSpeech = ['adjective', 'noun', 'verb', 'adverb'];

  @override
  List<Object?> get props => [
    id,
    term,
    phonetic,
    partOfSpeech,
    definition,
    example,
    origin,
    level,
    synonyms,
    antonyms,
    rootIds,
    isCustom,
  ];
}

/// A Latin or Greek element shared by several words.
class Root extends Entity {
  const Root({
    required this.id,
    required this.form,
    required this.language,
    required this.meaning,
    required this.note,
  });

  @override
  final String id;

  /// How the root shows up in English, for example `luc, lum`.
  final String form;
  final String language;
  final String meaning;
  final String note;

  @override
  List<Object?> get props => [id, form, language, meaning, note];
}

class WordList extends Entity {
  const WordList({
    required this.id,
    required this.name,
    this.description = '',
    this.wordIds = const [],
  });

  @override
  final String id;
  final String name;
  final String description;
  final List<String> wordIds;

  WordList toggled(String wordId) => withWords(
    wordIds.contains(wordId)
        ? wordIds.where((w) => w != wordId).toList()
        : [...wordIds, wordId],
  );

  WordList withWords(List<String> wordIds) =>
      WordList(id: id, name: name, description: description, wordIds: wordIds);

  @override
  List<Object?> get props => [id, name, description, wordIds];
}

/// The same word all day, cycling through the dictionary one per day. Words
/// added by the reader are left out.
Word wordOfTheDay(List<Word> words, DateTime day) {
  final sorted = words.where((w) => !w.isCustom).toList()
    ..sort((a, b) => a.id.compareTo(b.id));
  final days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2024)).inDays;
  // Stepping by a number coprime to the length avoids alphabetical order.
  var step = sorted.length ~/ 3 + 1;
  while (step.gcd(sorted.length) != 1) {
    step++;
  }
  return sorted[days * step % sorted.length];
}

/// Matches on term first, then synonyms and definitions.
List<Word> searchWords(List<Word> words, String query) {
  final q = query.trim().toLowerCase();
  int rank(Word w) {
    final term = w.term.toLowerCase();
    if (term.startsWith(q)) return 0;
    if (term.contains(q)) return 1;
    if (w.synonyms.any((s) => s.toLowerCase().contains(q))) return 2;
    return w.definition.toLowerCase().contains(q) ? 3 : 4;
  }

  return words.where((w) => rank(w) < 4).toList()..sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : a.term.compareTo(b.term);
  });
}

/// Finds [term] in [text], accepting endings such as -s, -d, -ing or -ly.
/// Null when the word is not used.
({int start, int end})? findUse(String text, String term) {
  final word = term.toLowerCase().trim();
  if (word.isEmpty) return null;
  final stem = word.length > 4 && RegExp(r'[ey]$').hasMatch(word)
      ? word.substring(0, word.length - 1)
      : word;
  final match = RegExp(
    '(?<![a-z])${RegExp.escape(stem)}[a-z]{0,4}(?![a-z])',
  ).firstMatch(text.toLowerCase());
  return match == null ? null : (start: match.start, end: match.end);
}
