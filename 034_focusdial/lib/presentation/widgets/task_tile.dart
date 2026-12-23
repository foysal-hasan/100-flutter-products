import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../cubits/timer_cubit.dart';
import '../pages/task_page.dart';
import 'visuals.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, this.showProject = true});

  final FocusTask task;
  final bool showProject;

  @override
  Widget build(BuildContext context) {
    final project = context.projectOf(task.id);
    final color = Color(project?.color ?? 0xFF94A3B8);
    final spent = context
        .watch<CollectionCubit<FocusSession>>()
        .state
        .items
        .where((s) => s.taskId == task.id && s.completed)
        .length;
    final over = spent > task.estimate;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.sm),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        onTap: () => context.push<void>(TaskPage(taskId: task.id)),
        child: Row(
          children: [
            Checkbox(
              value: task.done,
              semanticLabel: 'Finish ${task.title}',
              onChanged: (v) => context
                  .read<CollectionCubit<FocusTask>>()
                  .update(task.copyWith(done: v)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: task.done ? context.muted : null,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (showProject && project != null) ...[
                        Flexible(
                          child: Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelMedium?.copyWith(
                              color: context.readable(color),
                            ),
                          ),
                        ),
                        const SizedBox(width: Gap.sm),
                      ],
                      Text(
                        '$spent/${task.estimate} sessions',
                        style: context.text.labelMedium?.copyWith(
                          color: over ? const Color(0xFFEAB308) : context.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!task.done)
              IconButton(
                tooltip: 'Focus on ${task.title}',
                onPressed: () {
                  context.read<TimerCubit>().linkTask(task.id);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  AppShell.goTo(context, 0);
                },
                icon: const Icon(Icons.play_circle_outline_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
