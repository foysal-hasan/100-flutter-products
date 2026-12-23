import 'package:courseway/core/core.dart';

import '../../domain/note.dart';
import '../learn_context.dart';
import '../pages/lesson_page.dart';
import '../pages/note_sheet.dart';

/// A note with its quote. Tapping edits it.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, this.showSource = true});

  final Note note;

  /// Shows the course and links to the lesson.
  final bool showSource;

  @override
  Widget build(BuildContext context) {
    final course = context.course(note.courseId);
    final lesson = course?.lesson(note.lessonId);
    final color = Color(course?.color ?? 0xFF0F766E);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.sheet<void>(
          (_) => NoteSheet(
            courseId: note.courseId,
            lessonId: note.lessonId,
            note: note,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.quote.isNotEmpty) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        note.quote,
                        style: context.text.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: context.colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              note.text,
              style: context.text.bodyLarge?.copyWith(height: 1.45),
            ),
            if (showSource && lesson != null) ...[
              const SizedBox(height: 10),
              Row(
                spacing: 8,
                children: [
                  Flexible(
                    child: InkWell(
                      onTap: () => context.push<void>(
                        LessonPage(
                          courseId: note.courseId,
                          lessonId: note.lessonId,
                        ),
                      ),
                      child: Pill(
                        lesson.title,
                        icon: Icons.article_outlined,
                        color: context.colors.brightness == Brightness.dark
                            ? Color.lerp(color, Colors.white, 0.5)
                            : color,
                      ),
                    ),
                  ),
                  Text(
                    Fmt.dayMonth(note.updatedAt),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (note.pinned)
                    Icon(
                      Icons.push_pin_rounded,
                      size: 16,
                      color: context.colors.tertiary,
                      semanticLabel: 'Pinned',
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
