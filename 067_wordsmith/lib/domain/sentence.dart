import 'package:wordsmith/core/core.dart';

import 'word.dart';

/// A sentence the reader wrote with a word.
class Sentence extends Entity {
  const Sentence({
    required this.id,
    required this.wordId,
    required this.text,
    required this.at,
  });

  @override
  final String id;
  final String wordId;
  final String text;
  final DateTime at;

  @override
  List<Object?> get props => [id, wordId, text, at];
}

/// Problem with a draft sentence, or null when it can be saved.
String? checkSentence(String text, Word word) {
  final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.length < 4) return 'Write at least four words';
  if (findUse(text, word.term) == null) {
    return 'Use "${word.term.toLowerCase()}" in your sentence';
  }
  return null;
}
