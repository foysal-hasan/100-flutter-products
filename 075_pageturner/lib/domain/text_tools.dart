import 'package:pageturner/core/core.dart';

import 'book.dart';

final _abbreviation = RegExp(r'\b(Mr|Mrs|Ms|Dr|St)\.$');
final _wordCharacter = RegExp(r"[A-Za-z'\-]");

/// The sentence around [index], as a character range without outer spaces.
/// Paragraphs always end a sentence; titles such as "Mrs." do not.
(int, int) sentenceAt(String text, int index) {
  bool endsAt(int i) {
    if (text[i] == '\n') return true;
    if (!'.!?'.contains(text[i])) return false;
    return !_abbreviation.hasMatch(text.substring(i < 5 ? 0 : i - 5, i + 1));
  }

  if (text.isEmpty) return (0, 0);
  final at = index.clamp(0, text.length - 1);
  var start = at;
  while (start > 0) {
    // A closing quote belongs to the sentence before it.
    final before = text[start - 1] == '"' && start > 1 ? start - 2 : start - 1;
    if (endsAt(before) && (text[start] == ' ' || text[start] == '\n')) break;
    if (text[start - 1] == '\n') break;
    start--;
  }
  var end = at;
  while (end < text.length && !endsAt(end)) {
    end++;
  }
  if (end < text.length && text[end] != '\n') end++;
  if (end < text.length && text[end] == '"') end++;
  while (start < end && text[start].trim().isEmpty) {
    start++;
  }
  return (start, end);
}

/// The word around [index] in lower case, or an empty string between words.
String wordAt(String text, int index) {
  if (index < 0 ||
      index >= text.length ||
      !_wordCharacter.hasMatch(text[index])) {
    return '';
  }
  var start = index;
  while (start > 0 && _wordCharacter.hasMatch(text[start - 1])) {
    start--;
  }
  var end = index;
  while (end < text.length && _wordCharacter.hasMatch(text[end])) {
    end++;
  }
  return text
      .substring(start, end)
      .toLowerCase()
      .replaceAll(RegExp(r"^['\-]+|('s)?['\-]*$"), '');
}

/// Finds [word] in [glossary], also as a plural or an inflected verb.
String? defineWord(String word, Map<String, String> glossary) {
  final w = word.trim().toLowerCase();
  for (final candidate in [
    w,
    for (final ending in ['s', 'es', 'ed', 'd', 'ing'])
      if (w.length > ending.length + 2 && w.endsWith(ending))
        w.substring(0, w.length - ending.length),
  ]) {
    if (glossary[candidate] case final meaning?) return meaning;
  }
  return null;
}

/// One match of a search inside a book.
class SearchHit extends Equatable {
  const SearchHit({
    required this.at,
    required this.before,
    required this.match,
    required this.after,
  });

  final Locator at;
  final String before;
  final String match;
  final String after;

  @override
  List<Object?> get props => [at, before, match, after];
}

String _oneLine(String text) => text.replaceAll(RegExp(r'\s+'), ' ');

/// Every place [query] occurs, in reading order, with some text around it.
List<SearchHit> searchBook(Book book, String query, {int limit = 100}) {
  final q = query.trim().toLowerCase();
  if (q.length < 2) return const [];
  final hits = <SearchHit>[];
  for (final (c, chapter) in book.chapters.indexed) {
    final text = chapter.text;
    final lower = text.toLowerCase();
    var i = lower.indexOf(q);
    while (i >= 0 && hits.length < limit) {
      final end = i + q.length;
      final from = i > 40 ? text.indexOf(' ', i - 40) + 1 : 0;
      final next = end + 60 < text.length ? text.indexOf(' ', end + 60) : -1;
      final to = next < 0 ? text.length : next;
      hits.add(
        SearchHit(
          at: Locator(c, i),
          before: _oneLine(text.substring(from > i ? i : from, i)),
          match: text.substring(i, end),
          after: _oneLine(text.substring(end, to)),
        ),
      );
      i = lower.indexOf(q, end);
    }
  }
  return hits;
}
