import 'package:wordsmith/core/core.dart';

/// One dictionary entry. [pos] is `a`, `n` or `v`; [roots], [synonyms] and
/// [antonyms] are comma separated.
Json seedWord(
  String term,
  String phonetic,
  String pos,
  String level,
  String definition,
  String example,
  String origin, {
  String roots = '',
  required String synonyms,
  String antonyms = '',
}) => {
  'id': term.toLowerCase(),
  'term': term,
  'phonetic': phonetic,
  'partOfSpeech': const {'a': 'adjective', 'n': 'noun', 'v': 'verb'}[pos],
  'level': level,
  'definition': definition,
  'example': example,
  'origin': origin,
  'synonyms': _split(synonyms),
  'antonyms': _split(antonyms),
  'rootIds': _split(roots),
  'isCustom': false,
};

List<String> _split(String value) =>
    value.isEmpty ? const [] : value.split(',').map((s) => s.trim()).toList();
