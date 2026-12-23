import 'package:courseway/core/core.dart';

import '../../domain/course.dart';
import '../learn_context.dart';
import '../pages/course_page.dart';
import 'course_cover.dart';

/// Star, average and number of learners.
class RatingLine extends StatelessWidget {
  const RatingLine({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final rating = context.watchRatings[course.id];
    return Row(
      spacing: 4,
      children: [
        Icon(Icons.star_rounded, size: 17, color: context.colors.tertiary),
        Text(
          rating?.toStringAsFixed(1) ?? 'New',
          style: context.text.labelLarge,
        ),
        Flexible(
          child: Text(
            '  ${Fmt.compact(course.learners)} learners',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Course row; shows progress once enrolled.
class CourseTile extends StatelessWidget {
  const CourseTile({super.key, required this.course, this.trailing});

  final Course course;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final enrolment = context.watchEnrolment(course.id);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => context.push<void>(CoursePage(courseId: course.id)),
        child: Row(
          children: [
            CourseCover(course: course, width: 72, height: 92),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(height: 1.25),
                  ),
                  Text(
                    '${context.teacherOf(course)?.name ?? ''}, '
                    '${course.minutes} min',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  if (enrolment == null)
                    RatingLine(course: course)
                  else if (enrolment.isCertified)
                    const Pill('Certified', icon: Icons.verified_rounded)
                  else ...[
                    const SizedBox(height: 2),
                    LinearProgressIndicator(
                      value: enrolment.progress(course),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                    Text(
                      '${enrolment.doneIn(course)} of '
                      '${course.lessons.length} lessons',
                      style: muted,
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
