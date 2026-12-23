import 'package:equatable/equatable.dart';

import 'document.dart';

enum SearchSort {
  relevance('Best match'),
  newest('Newest'),
  oldest('Oldest'),
  title('Title');

  const SearchSort(this.label);

  final String label;
}

class SearchQuery extends Equatable {
  const SearchQuery({
    this.text = '',
    this.kinds = const {},
    this.tags = const {},
    this.since,
    this.onlyStarred = false,
    this.sort = SearchSort.relevance,
  });

  final String text;
  final Set<DocumentKind> kinds;

  /// Documents must carry all of these.
  final Set<String> tags;
  final DateTime? since;
  final bool onlyStarred;
  final SearchSort sort;

  List<String> get words => text
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  int get filterCount =>
      kinds.length +
      tags.length +
      (since == null ? 0 : 1) +
      (onlyStarred ? 1 : 0);

  bool get isEmpty => words.isEmpty && filterCount == 0;

  SearchQuery copyWith({
    String? text,
    Set<DocumentKind>? kinds,
    Set<String>? tags,
    DateTime? Function()? since,
    bool? onlyStarred,
    SearchSort? sort,
  }) => SearchQuery(
    text: text ?? this.text,
    kinds: kinds ?? this.kinds,
    tags: tags ?? this.tags,
    since: since == null ? this.since : since(),
    onlyStarred: onlyStarred ?? this.onlyStarred,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [text, kinds, tags, since, onlyStarred, sort];
}

class SearchHit {
  const SearchHit({required this.document, required this.score, this.snippet});

  final ScanDocument document;
  final int score;

  /// Line of page text with a word that is missing from the title.
  final String? snippet;
}

/// Every word must appear in the title, tags, kind or page text. Matches in
/// the title count most. Locked and deleted documents are never found.
List<SearchHit> search(Iterable<ScanDocument> documents, SearchQuery query) {
  final hits = <SearchHit>[];
  final words = query.words;
  for (final document in documents) {
    if (!document.isVisible) continue;
    if (query.kinds.isNotEmpty && !query.kinds.contains(document.kind)) {
      continue;
    }
    if (!document.tags.toSet().containsAll(query.tags)) continue;
    if (query.since != null && document.createdAt.isBefore(query.since!)) {
      continue;
    }
    if (query.onlyStarred && !document.isStarred) continue;

    final title = document.title.toLowerCase();
    final labels = '${document.kind.label} ${document.tags.join(' ')}'
        .toLowerCase();
    final text = document.text.toLowerCase();
    var score = 0;
    var isMatch = true;
    for (final word in words) {
      final points =
          (title.startsWith(word)
              ? 12
              : title.contains(word)
              ? 8
              : 0) +
          (labels.contains(word) ? 4 : 0) +
          (text.contains(word) ? 1 : 0);
      if (points == 0) {
        isMatch = false;
        break;
      }
      score += points;
    }
    if (!isMatch) continue;
    final snippet = words
        .where((word) => !title.contains(word))
        .map((word) => _snippet(document.text, word))
        .nonNulls
        .firstOrNull;
    hits.add(SearchHit(document: document, score: score, snippet: snippet));
  }
  int byDate(SearchHit a, SearchHit b) =>
      b.document.createdAt.compareTo(a.document.createdAt);
  return hits..sort(
    (a, b) => switch (query.sort) {
      SearchSort.relevance =>
        b.score != a.score ? b.score.compareTo(a.score) : byDate(a, b),
      SearchSort.newest => byDate(a, b),
      SearchSort.oldest => byDate(b, a),
      SearchSort.title => a.document.title.toLowerCase().compareTo(
        b.document.title.toLowerCase(),
      ),
    },
  );
}

String? _snippet(String text, String word) => text
    .split('\n')
    .where((line) => line.toLowerCase().contains(word))
    .firstOrNull
    ?.trim();

/// Splits [text] into plain and matching parts, ignoring case.
List<({String text, bool isMatch})> highlight(String text, List<String> words) {
  if (words.isEmpty) return [(text: text, isMatch: false)];
  final pattern = RegExp(
    words.map(RegExp.escape).join('|'),
    caseSensitive: false,
  );
  final parts = <({String text, bool isMatch})>[];
  var end = 0;
  for (final match in pattern.allMatches(text)) {
    if (match.start > end) {
      parts.add((text: text.substring(end, match.start), isMatch: false));
    }
    parts.add((text: match.group(0)!, isMatch: true));
    end = match.end;
  }
  if (end < text.length) parts.add((text: text.substring(end), isMatch: false));
  return parts;
}
