import 'dart:math' as math;

import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../start_session.dart';
import 'chunky.dart';
import 'mascot.dart';
import 'palette.dart';
import '../pages/lesson_sheet.dart';

/// Lesson button on the winding path.
class PathNode extends StatelessWidget {
  const PathNode({
    super.key,
    required this.lesson,
    required this.status,
    required this.color,
    required this.index,
  });

  final Lesson lesson;
  final LessonStatus status;
  final Color color;

  /// Position in the course, which sets the horizontal offset.
  final int index;

  void _open(BuildContext context) => status == LessonStatus.locked
      ? context.toast('Finish the earlier lessons to unlock ${lesson.title}.')
      : context.sheet<void>(
          (_) => LessonSheet(lessonId: lesson.id, opener: context),
        );

  @override
  Widget build(BuildContext context) {
    final isLocked = status == LessonStatus.locked;
    final isCurrent = status == LessonStatus.current;
    final fill = isLocked
        ? Color.alphaBlend(
            context.colors.outlineVariant,
            context.colors.surface,
          )
        : color;
    final shift = math.sin(index * math.pi / 2.5) * 0.55;
    final button = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCurrent) ...[
          Pill('START', color: color),
          const SizedBox(height: 6),
        ],
        SizedBox.square(
          dimension: 84,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isCurrent)
                SizedBox.square(
                  dimension: 84,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 4,
                    color: color.withValues(alpha: 0.28),
                  ),
                ),
              SizedBox(
                width: 68,
                height: 73,
                child: Chunky(
                  shape: BoxShape.circle,
                  color: fill,
                  semanticLabel: '${lesson.title}, ${status.name}',
                  onTap: () => _open(context),
                  child: Center(
                    child: Icon(
                      status == LessonStatus.done
                          ? Icons.check_rounded
                          : isLocked
                          ? Icons.lock_rounded
                          : courseIcon(lesson.icon),
                      size: 30,
                      color: isLocked
                          ? context.colors.onSurfaceVariant
                          : inkOn(color),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          lesson.title,
          style: context.text.titleSmall?.copyWith(
            color: isLocked ? context.colors.onSurfaceVariant : null,
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(alignment: Alignment(shift, 0), child: button),
          if (isCurrent)
            Align(
              alignment: Alignment(shift > 0 ? -0.75 : 0.75, 0),
              child: const Mascot(size: 88, mood: Mood.cheering),
            ),
        ],
      ),
    );
  }
}

/// Trophy at the end of a unit: test out early or show it is complete.
class CheckpointNode extends StatelessWidget {
  const CheckpointNode({super.key, required this.unit, required this.isDone});

  final CourseUnit unit;
  final bool isDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 10, 0, 22),
    child: AppCard(
      onTap: () => context.startCheckpoint(unit),
      child: Row(
        spacing: 14,
        children: [
          Icon(
            isDone ? Icons.emoji_events_rounded : Icons.fast_forward_rounded,
            size: 32,
            color: isDone
                ? context.colors.tertiary
                : context.colors.onSurfaceVariant,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDone ? 'Unit complete' : 'Know this already?',
                  style: context.text.titleMedium,
                ),
                Text(
                  isDone
                      ? 'Retake the checkpoint any time'
                      : 'Pass the checkpoint to skip ahead',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
