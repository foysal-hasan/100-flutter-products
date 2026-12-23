import 'package:moodlight/core/core.dart';

import 'activity.dart';
import 'mood_entry.dart';

/// Search and filters of the journal.
class EntryQuery extends Equatable {
  const EntryQuery({
    this.text = '',
    this.moods = const {},
    this.activityId,
    this.onlyNotes = false,
    this.onlyFavorites = false,
    this.oldestFirst = false,
  });

  final String text;

  /// Empty means every mood.
  final Set<Mood> moods;
  final String? activityId;
  final bool onlyNotes;
  final bool onlyFavorites;
  final bool oldestFirst;

  int get filterCount => [
    moods.isNotEmpty,
    activityId != null,
    onlyNotes,
    onlyFavorites,
  ].where((on) => on).length;

  EntryQuery withText(String text) => EntryQuery(
    text: text,
    moods: moods,
    activityId: activityId,
    onlyNotes: onlyNotes,
    onlyFavorites: onlyFavorites,
    oldestFirst: oldestFirst,
  );

  List<MoodEntry> apply(Iterable<MoodEntry> entries) {
    final needle = text.trim().toLowerCase();
    return entries
        .where(
          (e) =>
              (needle.isEmpty ||
                  e.note.toLowerCase().contains(needle) ||
                  e.emotions.any((w) => w.toLowerCase().contains(needle))) &&
              (moods.isEmpty || moods.contains(e.mood)) &&
              (activityId == null || e.activities.contains(activityId)) &&
              (!onlyNotes || e.note.isNotEmpty) &&
              (!onlyFavorites || e.isFavorite),
        )
        .toList()
      ..sort(
        (a, b) => oldestFirst ? a.at.compareTo(b.at) : b.at.compareTo(a.at),
      );
  }

  @override
  List<Object?> get props => [
    text,
    moods,
    activityId,
    onlyNotes,
    onlyFavorites,
    oldestFirst,
  ];
}

/// Spreadsheet export of [entries] in the given order.
String entriesToCsv(
  Iterable<MoodEntry> entries,
  Iterable<Activity> activities,
) {
  final names = {for (final a in activities) a.id: a.name};
  String cell(Object? value) {
    var text = '${value ?? ''}';
    // A leading formula character would be executed by spreadsheet software.
    if (text.startsWith(RegExp('[=+@-]'))) text = "'$text";
    return text.contains(RegExp('[",\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  return [
    'date,mood,score,emotions,activities,energy,sleep_hours,note',
    for (final e in entries)
      [
        e.at.toIso8601String(),
        e.mood.label,
        e.mood.score,
        e.emotions.join('; '),
        e.activities.map((id) => names[id] ?? 'Deleted').join('; '),
        e.energy,
        e.sleepHours,
        e.note,
      ].map(cell).join(','),
  ].join('\n');
}
