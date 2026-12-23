import 'package:classmate/core/core.dart';

import '../../domain/assignment.dart';
import '../../domain/course.dart';
import '../pages/assignment_page.dart';
import '../planner_context.dart';

class AssignmentTile extends StatelessWidget {
  const AssignmentTile({super.key, required this.assignment, this.course});

  final Assignment assignment;
  final Course? course;

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final now = DateTime.now();
    final late = a.isOverdue(now);
    final tone = context.courseTone(course?.color);
    final steps = a.steps.where((s) => s.isDone).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(4, 10, 14, 10),
        onTap: () =>
            context.push<void>(AssignmentPage(assignmentId: assignment.id)),
        child: Row(
          children: [
            Checkbox(
              value: a.isDone,
              shape: const CircleBorder(),
              activeColor: tone,
              side: BorderSide(color: tone, width: 2),
              onChanged: (_) => context.toggleTask(a),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      decoration: a.isDone ? TextDecoration.lineThrough : null,
                      color: a.isDone ? context.colors.onSurfaceVariant : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: course?.name ?? 'No course',
                          style: TextStyle(
                            color: tone,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: a.isDone
                              ? ' · Done'
                              : ' · ${dueLabel(a.due, now)}',
                          style: TextStyle(
                            color: late
                                ? context.colors.error
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            if (a.repeatWeeks > 0)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.repeat_rounded,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            if (a.steps.isNotEmpty && !a.isDone)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  '$steps/${a.steps.length}',
                  style: context.text.labelMedium,
                ),
              ),
            if (a.priority == Priority.high && !a.isDone)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.flag_rounded,
                  size: 20,
                  color: context.colors.tertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
