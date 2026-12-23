import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/exam.dart';
import '../pages/exam_page.dart';
import '../planner_context.dart';

class ExamTile extends StatelessWidget {
  const ExamTile({super.key, required this.exam, this.course});

  final Exam exam;
  final Course? course;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isPast = exam.isPast(now);
    final days = exam.daysUntil(now);
    final tone = isPast
        ? context.colors.onSurfaceVariant
        : context.courseTone(course?.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(ExamPage(examId: exam.id)),
        child: Row(
          children: [
            Container(
              width: 54,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '${exam.start.day}',
                    style: context.text.titleLarge?.copyWith(color: tone),
                  ),
                  Text(
                    Fmt.pattern('MMM', exam.start),
                    style: context.text.labelSmall?.copyWith(color: tone),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${course?.name ?? 'Course'} · ${Fmt.time(exam.start)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (!isPast && exam.topics.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: exam.readiness,
                        minHeight: 5,
                        color: tone,
                        backgroundColor: tone.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Pill(
              isPast
                  ? 'Past'
                  : switch (days) {
                      0 => 'Today',
                      1 => 'Tomorrow',
                      _ => '$days days',
                    },
              color: isPast || days > 3 ? tone : context.colors.error,
            ),
          ],
        ),
      ),
    );
  }
}
