import 'package:calmspace/core/core.dart';

import '../../domain/course.dart';
import '../pages/course_page.dart';
import 'scene_art.dart';

class CourseCard extends StatelessWidget {
  const CourseCard(this.progress, {super.key});

  final CourseProgress progress;

  @override
  Widget build(BuildContext context) {
    final course = progress.course;
    final next = progress.next;
    final line = next == null
        ? 'Finished'
        : progress.started
        ? 'Lesson ${next + 1}: ${course.lessons[next].title}'
        : '${course.lessons.length} lessons with ${course.guide}';
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(CoursePage(courseId: course.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 96,
            width: double.infinity,
            child: SceneArt(
              color: Color(course.color),
              seed: course.title.length,
              night: course.title.contains('Sleep'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.md),
                LessonDots(progress),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One segment per lesson, filled when done.
class LessonDots extends StatelessWidget {
  const LessonDots(this.progress, {super.key});

  final CourseProgress progress;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '${progress.completed} of ${progress.course.lessons.length} lessons done',
    child: Row(
      spacing: 4,
      children: [
        for (var i = 0; i < progress.course.lessons.length; i++)
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: progress.status(i) == LessonStatus.done
                    ? Color(progress.course.color)
                    : context.colors.outlineVariant,
              ),
            ),
          ),
      ],
    ),
  );
}
