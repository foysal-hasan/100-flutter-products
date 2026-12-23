import 'package:inkpad/core/core.dart';

import '../domain/note.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Note noteFromJson(Json json) => Note(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  color: NoteColor.values.byName(json['color'] as String),
  labels: (json['labels'] as List<dynamic>).cast<String>().toList(),
  notebookId: json['notebookId'] as String?,
  pinned: json['pinned'] as bool? ?? false,
  status: NoteStatus.values.byName(json['status'] as String),
  reminder: switch (json['reminder']) {
    final Json r => Reminder(
      DateTime.parse(r['at'] as String),
      repeat: ReminderRepeat.values.byName(r['repeat'] as String),
    ),
    _ => null,
  },
  journalDay: _date(json['journalDay']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  trashedAt: _date(json['trashedAt']),
  versions: [
    for (final v
        in (json['versions'] as List<dynamic>? ?? const []).cast<Json>())
      NoteVersion(
        at: DateTime.parse(v['at'] as String),
        title: v['title'] as String,
        body: v['body'] as String,
      ),
  ],
);

Json noteToJson(Note note) => {
  'id': note.id,
  'title': note.title,
  'body': note.body,
  'color': note.color.name,
  'labels': note.labels,
  'notebookId': note.notebookId,
  'pinned': note.pinned,
  'status': note.status.name,
  'reminder': switch (note.reminder) {
    null => null,
    final r => {'at': r.at.toIso8601String(), 'repeat': r.repeat.name},
  },
  'journalDay': note.journalDay?.toIso8601String(),
  'createdAt': note.createdAt.toIso8601String(),
  'updatedAt': note.updatedAt.toIso8601String(),
  'trashedAt': note.trashedAt?.toIso8601String(),
  'versions': [
    for (final v in note.versions)
      {'at': v.at.toIso8601String(), 'title': v.title, 'body': v.body},
  ],
};

Notebook notebookFromJson(Json json) => Notebook(
  id: json['id'] as String,
  name: json['name'] as String,
  color: (json['color'] as num).toInt(),
  description: json['description'] as String? ?? '',
);

Json notebookToJson(Notebook notebook) => {
  'id': notebook.id,
  'name': notebook.name,
  'color': notebook.color,
  'description': notebook.description,
};

NoteTemplate templateFromJson(Json json) => NoteTemplate(
  id: json['id'] as String,
  name: json['name'] as String,
  body: json['body'] as String,
  color: NoteColor.values.byName(json['color'] as String),
);

Json templateToJson(NoteTemplate template) => {
  'id': template.id,
  'name': template.name,
  'body': template.body,
  'color': template.color.name,
};
