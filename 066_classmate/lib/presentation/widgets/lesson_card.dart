import 'package:classmate/core/core.dart';

import '../../domain/attendance.dart';
import '../../domain/course.dart';
import '../pages/course_page.dart';

/// Timetable entry with its time, place and attendance.
class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    required this.now,
    this.presence,
  });

  final Lesson lesson;
  final DateTime now;
  final Presence? presence;

  @override
  Widget build(BuildContext context) {
    final course = lesson.course;
    final tone = Color(course.color);
    final isPast = lesson.end.isBefore(now);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clockLabel(lesson.meeting.startMinute),
                    style: context.text.titleSmall,
                  ),
                  Text(clockLabel(lesson.meeting.endMinute), style: muted),
                ],
              ),
            ),
          ),
          Expanded(
            child: Material(
              color: tone.withValues(alpha: isPast ? 0.06 : 0.12),
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () =>
                    context.push<void>(CoursePage(courseId: course.id)),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: tone.withValues(alpha: isPast ? 0.4 : 1),
                        width: 5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${lesson.room} · ${course.teacher}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (lesson.isLive(now))
                        const Pill('Now', icon: Icons.circle)
                      else if (presence != null)
                        PresencePill(presence!),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PresencePill extends StatelessWidget {
  const PresencePill(this.presence, {super.key});

  final Presence presence;

  static Color colorOf(BuildContext context, Presence p) => switch (p) {
    Presence.present => const Color(0xFF16A34A),
    Presence.late => const Color(0xFFD97706),
    Presence.absent => context.colors.error,
    Presence.excused => context.colors.onSurfaceVariant,
  };

  static IconData iconOf(Presence p) => switch (p) {
    Presence.present => Icons.check_rounded,
    Presence.late => Icons.schedule_rounded,
    Presence.absent => Icons.close_rounded,
    Presence.excused => Icons.event_busy_outlined,
  };

  @override
  Widget build(BuildContext context) => Pill(
    presence.label,
    icon: iconOf(presence),
    color: colorOf(context, presence),
  );
}
