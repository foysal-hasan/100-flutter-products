import 'package:daybook/core/core.dart' show Equatable;

import 'diary_entry.dart';
import 'story.dart';

/// Filters of the search page. All conditions must hold; an entry needs every
/// chosen tag and any of the chosen moods.
class DiaryQuery extends Equatable {
  const DiaryQuery({
    this.text = '',
    this.journalId,
    this.moods = const {},
    this.tags = const {},
    this.favouritesOnly = false,
    this.oldestFirst = false,
  });

  final String text;
  final String? journalId;
  final Set<Mood> moods;
  final Set<String> tags;
  final bool favouritesOnly;
  final bool oldestFirst;

  bool get isEmpty =>
      text.trim().isEmpty &&
      journalId == null &&
      moods.isEmpty &&
      tags.isEmpty &&
      !favouritesOnly;

  DiaryQuery copyWith({
    String? text,
    String? Function()? journalId,
    Set<Mood>? moods,
    Set<String>? tags,
    bool? favouritesOnly,
    bool? oldestFirst,
  }) => DiaryQuery(
    text: text ?? this.text,
    journalId: journalId == null ? this.journalId : journalId(),
    moods: moods ?? this.moods,
    tags: tags ?? this.tags,
    favouritesOnly: favouritesOnly ?? this.favouritesOnly,
    oldestFirst: oldestFirst ?? this.oldestFirst,
  );

  List<DiaryEntry> apply(Iterable<DiaryEntry> entries) {
    final found = newestFirst(
      entries.where(
        (e) =>
            e.matches(text) &&
            (journalId == null || e.journalId == journalId) &&
            (moods.isEmpty || moods.contains(e.mood)) &&
            tags.every(e.tags.contains) &&
            (!favouritesOnly || e.favourite),
      ),
    );
    return oldestFirst ? found.reversed.toList() : found;
  }

  @override
  List<Object?> get props => [
    text,
    journalId,
    moods,
    tags,
    favouritesOnly,
    oldestFirst,
  ];
}

/// Part of the story around the first match of [query], or its beginning.
String excerpt(DiaryEntry entry, String query, {int length = 140}) {
  final text = plainStory(entry.body);
  final needle = query.trim().toLowerCase();
  final at = needle.isEmpty ? -1 : text.toLowerCase().indexOf(needle);
  if (at < 60) return text;
  final from = text.indexOf(' ', at - 50) + 1;
  final to = from + length;
  return '…${text.substring(from, to > text.length ? text.length : to)}';
}

/// The entries as one Markdown document, oldest first.
String toMarkdown(
  Iterable<DiaryEntry> entries,
  String Function(DateTime) date,
) => newestFirst(entries).reversed
    .map(
      (e) => [
        '# ${e.title}',
        '*${[date(e.date), if (e.place.isNotEmpty) e.place].join(', ')}*',
        if (e.prompt.isNotEmpty) '> ${e.prompt}',
        e.body,
        if (e.tags.isNotEmpty) e.tags.map((t) => '#$t').join(' '),
      ].join('\n\n'),
    )
    .join('\n\n---\n\n');
