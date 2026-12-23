import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';

/// Goal, progress, remaining effort and deadline of a project.
class ProjectHeader extends StatelessWidget {
  const ProjectHeader({super.key, required this.project, required this.tasks});

  final Project project;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final color = Color(project.color);
    final rate = completionRate(tasks);
    final open = tasks.where((t) => !t.isDone);
    final effort = open.fold<int>(0, (sum, t) => sum + t.estimate);
    final deadline = project.deadline;
    final daysLeft = deadline == null
        ? null
        : (deadline.dateOnly.difference(DateTime.now().dateOnly).inHours / 24)
              .round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (project.archived)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Pill('Archived', icon: Icons.archive_outlined),
                    ),
                  Text(project.name, style: context.text.headlineMedium),
                  if (project.goal.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      project.goal,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Gap.lg),
            ProgressRing(
              value: rate,
              size: 72,
              thickness: 8,
              color: color,
              child: Text(Fmt.percent(rate), style: context.text.titleSmall),
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              _Figure(value: '${open.length}', label: 'Open'),
              _Figure(
                value: effort == 0 ? 'None' : formatMinutes(effort),
                label: 'Work left',
              ),
              _Figure(
                value: switch (daysLeft) {
                  null => 'Open',
                  < 0 => 'Passed',
                  0 => 'Today',
                  1 => '1 day',
                  final days => '$days days',
                },
                label: deadline == null
                    ? 'No deadline'
                    : 'Until ${Fmt.dayMonth(deadline)}',
                color: daysLeft != null && daysLeft < 0 && !project.archived
                    ? context.colors.error
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: context.text.titleMedium?.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
