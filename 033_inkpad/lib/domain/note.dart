import 'package:inkpad/core/core.dart';

enum NoteStatus { active, archived, trashed }

enum NoteColor { paper, butter, peach, rose, lilac, sky, mint }

enum ReminderRepeat {
  never('Once'),
  daily('Every day'),
  weekly('Every week');

  const ReminderRepeat(this.label);

  final String label;
}

class Reminder extends Equatable {
  const Reminder(this.at, {this.repeat = ReminderRepeat.never});

  final DateTime at;
  final ReminderRepeat repeat;

  /// The reminder after this one is done, always later than [now]. Null when it
  /// does not repeat.
  Reminder? next(DateTime now) {
    final step = switch (repeat) {
      ReminderRepeat.never => null,
      ReminderRepeat.daily => 1,
      ReminderRepeat.weekly => 7,
    };
    if (step == null) return null;
    var next = at;
    do {
      next = DateTime(
        next.year,
        next.month,
        next.day + step,
        next.hour,
        next.minute,
      );
    } while (!next.isAfter(now));
    return Reminder(next, repeat: repeat);
  }

  @override
  List<Object?> get props => [at, repeat];
}

/// An earlier state of a note, as it was until [at].
class NoteVersion extends Equatable {
  const NoteVersion({
    required this.at,
    required this.title,
    required this.body,
  });

  final DateTime at;
  final String title;
  final String body;

  @override
  List<Object?> get props => [at, title, body];
}

class Notebook extends Entity {
  const Notebook({
    required this.id,
    required this.name,
    required this.color,
    this.description = '',
  });

  @override
  final String id;
  final String name;
  final int color;
  final String description;

  @override
  List<Object?> get props => [id, name, color, description];
}

class NoteTemplate extends Entity {
  const NoteTemplate({
    required this.id,
    required this.name,
    required this.body,
    this.color = NoteColor.paper,
  });

  @override
  final String id;
  final String name;

  /// May contain `{date}` and `{weekday}`, replaced when the template is used.
  final String body;
  final NoteColor color;

  Note createNote({
    required String id,
    required DateTime now,
    String? notebookId,
  }) {
    String fill(String text) => text
        .replaceAll('{date}', Fmt.date(now))
        .replaceAll('{weekday}', Fmt.pattern('EEEE', now));
    return Note(
      id: id,
      title: '${fill(name)}, ${Fmt.dayMonth(now)}',
      body: fill(body),
      color: color,
      notebookId: notebookId,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  List<Object?> get props => [id, name, body, color];
}

class Note extends Entity {
  const Note({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.title = '',
    this.body = '',
    this.color = NoteColor.paper,
    this.labels = const [],
    this.notebookId,
    this.pinned = false,
    this.status = NoteStatus.active,
    this.reminder,
    this.journalDay,
    this.trashedAt,
    this.versions = const [],
  });

  @override
  final String id;
  final String title;

  /// Text with light Markdown, see `markup.dart`.
  final String body;
  final NoteColor color;
  final List<String> labels;
  final String? notebookId;
  final bool pinned;
  final NoteStatus status;
  final Reminder? reminder;

  /// Set on journal entries, which exist once per day.
  final DateTime? journalDay;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? trashedAt;

  /// Newest first.
  final List<NoteVersion> versions;

  static const maxVersions = 20;

  /// Edits closer together than this belong to one version.
  static const versionGap = Duration(minutes: 10);

  bool get isBlank => title.trim().isEmpty && body.trim().isEmpty;
  bool get isJournal => journalDay != null;

  /// The title, or the first line for untitled notes.
  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final line = body
        .split('\n')
        .map(
          (l) => l.replaceAll(RegExp(r'^[#>\-\s]*(\[[ x]\])?\s*'), '').trim(),
        )
        .where((l) => l.isNotEmpty)
        .firstOrNull;
    return line ?? 'Untitled note';
  }

  int get words => RegExp(
    r"[\p{L}\p{N}][\p{L}\p{N}'’-]*",
    unicode: true,
  ).allMatches(body).length;

  Note copyWith({
    String? title,
    String? body,
    NoteColor? color,
    List<String>? labels,
    String? Function()? notebookId,
    bool? pinned,
    Reminder? Function()? reminder,
    DateTime? updatedAt,
    List<NoteVersion>? versions,
  }) => Note(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    color: color ?? this.color,
    labels: labels ?? this.labels,
    notebookId: notebookId == null ? this.notebookId : notebookId(),
    pinned: pinned ?? this.pinned,
    status: status,
    reminder: reminder == null ? this.reminder : reminder(),
    journalDay: journalDay,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    trashedAt: trashedAt,
    versions: versions ?? this.versions,
  );

  /// Applies new text and keeps the previous text as a version, unless the last
  /// edit was moments ago.
  Note edited({
    required String title,
    required String body,
    required DateTime now,
  }) {
    if (title == this.title && body == this.body) return this;
    final isNewSession = now.difference(updatedAt) >= versionGap;
    return copyWith(
      title: title,
      body: body,
      updatedAt: now,
      versions: isNewSession && !isBlank
          ? [
              NoteVersion(at: updatedAt, title: this.title, body: this.body),
              ...versions,
            ].take(maxVersions).toList()
          : versions,
    );
  }

  /// Brings back [version]. The current text becomes a version itself, so
  /// restoring can be reversed.
  Note restored(NoteVersion version, DateTime now) => copyWith(
    title: version.title,
    body: version.body,
    updatedAt: now,
    versions: [
      NoteVersion(at: updatedAt, title: title, body: body),
      ...versions,
    ].take(maxVersions).toList(),
  );

  /// Leaving the active notes drops the pin; the trash also drops the reminder.
  Note moveTo(NoteStatus next, DateTime now) => Note(
    id: id,
    title: title,
    body: body,
    color: color,
    labels: labels,
    notebookId: notebookId,
    pinned: pinned && next == NoteStatus.active,
    status: next,
    reminder: next == NoteStatus.trashed ? null : reminder,
    journalDay: journalDay,
    createdAt: createdAt,
    updatedAt: updatedAt,
    trashedAt: next == NoteStatus.trashed ? now : null,
    versions: versions,
  );

  /// Days until the trash deletes this note, at least zero.
  int daysUntilPurge(DateTime now, int retention) {
    final left = retention - now.difference(trashedAt ?? now).inDays;
    return left < 0 ? 0 : left;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    color,
    labels,
    notebookId,
    pinned,
    status,
    reminder,
    journalDay,
    createdAt,
    updatedAt,
    trashedAt,
    versions,
  ];
}

/// Trashed notes past their retention period.
List<Note> expiredTrash(List<Note> notes, DateTime now, int retention) => [
  for (final n in notes)
    if (n.status == NoteStatus.trashed &&
        n.trashedAt != null &&
        now.difference(n.trashedAt!).inDays >= retention)
      n,
];
