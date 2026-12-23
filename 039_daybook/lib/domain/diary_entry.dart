import 'package:daybook/core/core.dart' show DateOnly, Entity;

enum Mood {
  awful('Awful'),
  low('Low'),
  okay('Okay'),
  good('Good'),
  great('Great');

  const Mood(this.label);

  final String label;

  /// 1 to 5.
  int get score => index + 1;
}

/// A named notebook inside the diary.
class Journal extends Entity {
  const Journal({required this.id, required this.name, required this.color});

  @override
  final String id;
  final String name;
  final int color;

  @override
  List<Object?> get props => [id, name, color];
}

class DiaryEntry extends Entity {
  const DiaryEntry({
    required this.id,
    required this.date,
    required this.title,
    required this.body,
    this.prompt = '',
    this.journalId = '',
    this.mood,
    this.tags = const [],
    this.place = '',
    this.favourite = false,
  });

  @override
  final String id;
  final DateTime date;
  final String title;

  /// Text with light markup, see `parseStory`.
  final String body;
  final String prompt;
  final String journalId;
  final Mood? mood;

  /// Lower-case labels without a leading `#`.
  final List<String> tags;
  final String place;
  final bool favourite;

  int get wordCount => countWords(body);

  bool matches(String query) => '$title $body $prompt $place ${tags.join(' ')}'
      .toLowerCase()
      .contains(query.trim().toLowerCase());

  DiaryEntry copyWith({String? id, bool? favourite, String? journalId}) =>
      DiaryEntry(
        id: id ?? this.id,
        date: date,
        title: title,
        body: body,
        prompt: prompt,
        journalId: journalId ?? this.journalId,
        mood: mood,
        tags: tags,
        place: place,
        favourite: favourite ?? this.favourite,
      );

  @override
  List<Object?> get props => [
    id,
    date,
    title,
    body,
    prompt,
    journalId,
    mood,
    tags,
    place,
    favourite,
  ];
}

int countWords(String text) => RegExp(
  r"[\p{L}\p{N}][\p{L}\p{N}'’-]*",
  unicode: true,
).allMatches(text).length;

/// `#Long Walks ` becomes `long walks`. Null when nothing is left.
String? normaliseTag(String input) {
  final tag = input
      .replaceAll('#', '')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ');
  return tag.isEmpty ? null : tag;
}

List<DiaryEntry> newestFirst(Iterable<DiaryEntry> entries) =>
    entries.toList()..sort((a, b) => b.date.compareTo(a.date));

List<DiaryEntry> entriesOn(DateTime day, Iterable<DiaryEntry> entries) =>
    newestFirst(entries.where((e) => e.date.isSameDay(day)));

/// Entries from the same day and month in earlier years. On 28 February of a
/// common year this includes 29 February.
List<DiaryEntry> onThisDay(List<DiaryEntry> entries, DateTime day) {
  final isLeap = DateTime(day.year, 2, 29).month == 2;
  final alsoLeapDay = !isLeap && day.month == 2 && day.day == 28;
  return newestFirst(
    entries.where(
      (e) =>
          e.date.year < day.year &&
          e.date.month == day.month &&
          (e.date.day == day.day || (alsoLeapDay && e.date.day == 29)),
    ),
  );
}

/// Every tag with its number of uses, most used first.
List<(String, int)> tagCounts(Iterable<DiaryEntry> entries) {
  final counts = <String, int>{};
  for (final tag in entries.expand((e) => e.tags)) {
    counts.update(tag, (c) => c + 1, ifAbsent: () => 1);
  }
  return _ranked(counts);
}

/// Most used words of five letters or more.
List<(String, int)> topWords(Iterable<DiaryEntry> entries, {int limit = 10}) {
  final counts = <String, int>{};
  for (final e in entries) {
    for (final m in RegExp(r"[a-z']{5,}").allMatches(e.body.toLowerCase())) {
      if (_common.contains(m[0])) continue;
      counts.update(m[0]!, (c) => c + 1, ifAbsent: () => 1);
    }
  }
  return _ranked(counts).take(limit).toList();
}

const _common = {
  'about', 'after', 'again', 'always', 'because', 'before', 'being', //
  'could', 'every', 'first', 'nobody', 'other', 'their', 'there', 'these',
  'thing', 'things', 'three', 'under', 'until', 'where', 'which', 'while',
  'whole', 'would', 'still', 'never', 'without', 'instead', 'should',
};

List<(String, int)> _ranked(Map<String, int> counts) {
  final sorted = counts.entries.toList()
    ..sort(
      (a, b) => b.value != a.value ? b.value - a.value : a.key.compareTo(b.key),
    );
  return [for (final e in sorted) (e.key, e.value)];
}
