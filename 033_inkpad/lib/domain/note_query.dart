import 'package:inkpad/core/core.dart';

import 'markup.dart';
import 'note.dart';

enum NoteSort {
  edited('Last edited'),
  created('Newest first'),
  title('A to Z');

  const NoteSort(this.label);

  final String label;
}

class NoteQuery extends Equatable {
  const NoteQuery({
    this.text = '',
    this.status = NoteStatus.active,
    this.notebookId,
    this.labels = const {},
    this.colors = const {},
    this.withTasks = false,
    this.withReminder = false,
    this.sort = NoteSort.edited,
  });

  final String text;

  /// Null searches active and archived notes. The trash is never included.
  final NoteStatus? status;
  final String? notebookId;

  /// A note must carry all of these.
  final Set<String> labels;
  final Set<NoteColor> colors;

  /// Only notes with unfinished checklist items.
  final bool withTasks;
  final bool withReminder;
  final NoteSort sort;

  int get criteria => [
    notebookId != null,
    labels.isNotEmpty,
    colors.isNotEmpty,
    withTasks,
    withReminder,
    status == null,
  ].where((on) => on).length;

  NoteQuery copyWith({
    String? text,
    NoteStatus? Function()? status,
    String? Function()? notebookId,
    Set<String>? labels,
    Set<NoteColor>? colors,
    bool? withTasks,
    bool? withReminder,
    NoteSort? sort,
  }) => NoteQuery(
    text: text ?? this.text,
    status: status == null ? this.status : status(),
    notebookId: notebookId == null ? this.notebookId : notebookId(),
    labels: labels ?? this.labels,
    colors: colors ?? this.colors,
    withTasks: withTasks ?? this.withTasks,
    withReminder: withReminder ?? this.withReminder,
    sort: sort ?? this.sort,
  );

  List<String> get words => text
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  bool matches(Note note) {
    final statusFits = status == null
        ? note.status != NoteStatus.trashed
        : note.status == status;
    if (!statusFits ||
        notebookId != null && note.notebookId != notebookId ||
        colors.isNotEmpty && !colors.contains(note.color) ||
        withReminder && note.reminder == null ||
        !labels.every(note.labels.contains)) {
      return false;
    }
    if (withTasks) {
      final progress = checklistProgress(note.body);
      if (progress.done == progress.total) return false;
    }
    final haystack = '${note.title}\n${note.body}\n${note.labels.join('\n')}'
        .toLowerCase();
    return words.every(haystack.contains);
  }

  /// Matching notes. With search text, hits in the title come first.
  List<Note> apply(List<Note> notes) {
    final terms = words;
    bool inTitle(Note n) =>
        terms.isNotEmpty && terms.every(n.title.toLowerCase().contains);
    return notes.where(matches).toList()..sort((a, b) {
      if (inTitle(a) != inTitle(b)) return inTitle(a) ? -1 : 1;
      return switch (sort) {
        NoteSort.edited => b.updatedAt.compareTo(a.updatedAt),
        NoteSort.created => b.createdAt.compareTo(a.createdAt),
        NoteSort.title => a.displayTitle.toLowerCase().compareTo(
          b.displayTitle.toLowerCase(),
        ),
      };
    });
  }

  @override
  List<Object?> get props => [
    text,
    status,
    notebookId,
    labels,
    colors,
    withTasks,
    withReminder,
    sort,
  ];
}

/// The part of [body] around the first of [words], on one line.
String snippet(String body, List<String> words, {int length = 110}) {
  final flat = plainText(body).replaceAll(RegExp(r'\s+'), ' ').trim();
  final lower = flat.toLowerCase();
  final hits = [
    for (final word in words)
      if (lower.contains(word)) lower.indexOf(word),
  ]..sort();
  final start = hits.isEmpty || hits.first < 30 ? 0 : hits.first - 24;
  final end = (start + length).clamp(0, flat.length);
  return '${start > 0 ? '... ' : ''}${flat.substring(start, end)}'
      '${end < flat.length ? ' ...' : ''}';
}

/// Label names used outside the trash, with counts, alphabetically.
Map<String, int> labelCounts(List<Note> notes) {
  final counts = <String, int>{};
  for (final note in notes.where((n) => n.status != NoteStatus.trashed)) {
    for (final label in note.labels) {
      counts.update(label, (c) => c + 1, ifAbsent: () => 1);
    }
  }
  return Map.fromEntries(
    counts.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase())),
  );
}

/// Notes changed by renaming [from] to [to]. Renaming to an existing label
/// merges both; a null [to] removes the label.
List<Note> relabel(List<Note> notes, String from, String? to) => [
  for (final note in notes)
    if (note.labels.contains(from))
      note.copyWith(
        labels: {
          for (final label in note.labels)
            if (label != from) label else ?to,
        }.toList(),
      ),
];

enum ReminderGroup { overdue, today, week, later }

/// Notes with reminders in [ReminderGroup] order, soonest first.
Map<ReminderGroup, List<Note>> groupReminders(List<Note> notes, DateTime now) {
  final today = now.dateOnly;
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final nextWeek = DateTime(today.year, today.month, today.day + 7);
  final groups = <ReminderGroup, List<Note>>{};
  final due =
      notes
          .where((n) => n.reminder != null && n.status != NoteStatus.trashed)
          .toList()
        ..sort((a, b) => a.reminder!.at.compareTo(b.reminder!.at));
  for (final note in due) {
    final at = note.reminder!.at;
    final group = at.isBefore(now)
        ? ReminderGroup.overdue
        : at.isBefore(tomorrow)
        ? ReminderGroup.today
        : at.isBefore(nextWeek)
        ? ReminderGroup.week
        : ReminderGroup.later;
    (groups[group] ??= []).add(note);
  }
  return groups;
}
