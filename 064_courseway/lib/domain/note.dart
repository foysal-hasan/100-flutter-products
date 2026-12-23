import 'package:courseway/core/core.dart';

import 'course.dart';

/// A note taken in a lesson, optionally with a quoted passage.
class Note extends Entity {
  const Note({
    required this.id,
    required this.courseId,
    required this.lessonId,
    required this.text,
    required this.updatedAt,
    this.quote = '',
    this.pinned = false,
  });

  @override
  final String id;
  final String courseId;
  final String lessonId;
  final String text;
  final String quote;
  final DateTime updatedAt;
  final bool pinned;

  Note copyWith({String? text, DateTime? updatedAt, bool? pinned}) => Note(
    id: id,
    courseId: courseId,
    lessonId: lessonId,
    text: text ?? this.text,
    quote: quote,
    updatedAt: updatedAt ?? this.updatedAt,
    pinned: pinned ?? this.pinned,
  );

  @override
  List<Object?> get props => [
    id,
    courseId,
    lessonId,
    text,
    quote,
    updatedAt,
    pinned,
  ];
}

/// Pinned notes first, then the latest.
List<Note> findNotes(List<Note> notes, {String text = '', String? courseId}) {
  final needle = text.trim().toLowerCase();
  return notes
      .where((n) => courseId == null || n.courseId == courseId)
      .where((n) => '${n.text} ${n.quote}'.toLowerCase().contains(needle))
      .toList()
    ..sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
}

/// Notes as Markdown, grouped by course and in lesson order.
String notesToMarkdown(List<Note> notes, List<Course> courses) {
  final out = StringBuffer();
  for (final course in courses) {
    final own = notes.where((n) => n.courseId == course.id);
    if (own.isEmpty) continue;
    out.writeln('# ${course.title}\n');
    for (final lesson in course.lessons) {
      final here = own.where((n) => n.lessonId == lesson.id);
      if (here.isEmpty) continue;
      out.writeln('## ${lesson.title}\n');
      for (final note in here) {
        if (note.quote.isNotEmpty) out.writeln('> ${note.quote}\n');
        out.writeln('${note.text}\n');
      }
    }
  }
  return out.toString().trimRight();
}
