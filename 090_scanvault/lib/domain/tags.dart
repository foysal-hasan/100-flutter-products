import 'document.dart';

/// Trimmed, lower-case, single-spaced.
String cleanTag(String input) =>
    input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Tags of visible documents with their counts, most used first.
Map<String, int> countTags(Iterable<ScanDocument> documents) {
  final counts = <String, int>{};
  for (final tag in documents.where((d) => d.isVisible).expand((d) => d.tags)) {
    counts.update(tag, (n) => n + 1, ifAbsent: () => 1);
  }
  return Map.fromEntries(
    counts.entries.toList()..sort(
      (a, b) => b.value != a.value ? b.value - a.value : a.key.compareTo(b.key),
    ),
  );
}

/// Documents changed by renaming [from] to [to]; null removes the tag. Renaming
/// to an existing tag merges both without duplicates.
List<ScanDocument> retag(
  Iterable<ScanDocument> documents,
  String from,
  String? to,
) => [
  for (final document in documents)
    if (document.tags.contains(from))
      document.copyWith(
        tags: {
          for (final tag in document.tags) tag == from ? to : tag,
        }.nonNulls.toList(),
      ),
];
