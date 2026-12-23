import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/planner.dart';
import '../pages/course_page.dart';

/// Coloured banner for the running or next lesson.
class NextLessonCard extends StatelessWidget {
  const NextLessonCard({super.key, required this.planner});

  final Planner planner;

  String _when(Lesson lesson) {
    final now = planner.now;
    if (lesson.isLive(now)) {
      return 'Now, ${lesson.end.difference(now).inMinutes + 1} min left';
    }
    final wait = lesson.start.difference(now);
    if (wait.inMinutes < 60) return 'Next, in ${wait.inMinutes + 1} min';
    if (lesson.date.isSameDay(now)) return 'Next, today';
    return 'Next, ${Fmt.pattern('EEEE', lesson.date)}';
  }

  @override
  Widget build(BuildContext context) {
    final lesson = planner.nextLesson;
    if (lesson == null) {
      return AppCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.beach_access_rounded,
              size: 32,
              color: context.colors.tertiary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'No lessons in the next two weeks',
                style: context.text.titleMedium,
              ),
            ),
          ],
        ),
      );
    }
    final now = planner.now;
    final live = lesson.isLive(now);
    final left = planner.lessonsOn(now).where((l) => l.end.isAfter(now)).length;
    final light = Colors.white.withValues(alpha: 0.88);
    return Material(
      color: Color(lesson.course.color),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push<void>(CoursePage(courseId: lesson.course.id)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _when(lesson),
                style: context.text.labelLarge?.copyWith(color: light),
              ),
              const SizedBox(height: 6),
              Text(
                lesson.course.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Fact(
                    Icons.schedule_rounded,
                    '${clockLabel(lesson.meeting.startMinute)} to ${clockLabel(lesson.meeting.endMinute)}',
                  ),
                  const SizedBox(width: 16),
                  Flexible(child: _Fact(Icons.place_outlined, lesson.room)),
                ],
              ),
              if (live) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value:
                        now.difference(lesson.start).inSeconds /
                        (lesson.meeting.duration * 60),
                    minHeight: 6,
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
              ],
              if (left > 0) ...[
                const SizedBox(height: 10),
                Text(
                  left == 1 ? 'Last class today' : '$left classes left today',
                  style: context.text.bodySmall?.copyWith(color: light),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icon(icon, size: 17, color: Colors.white),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall?.copyWith(color: Colors.white),
        ),
      ),
    ],
  );
}
