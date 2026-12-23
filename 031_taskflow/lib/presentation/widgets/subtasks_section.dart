import 'package:taskflow/core/core.dart';

import '../../domain/task.dart';
import 'inline_input.dart';

class SubtasksSection extends StatelessWidget {
  const SubtasksSection({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionCubit<Task>>();
    final total = task.subtasks.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          total == 0 ? 'Subtasks' : 'Subtasks ${task.doneSubtasks}/$total',
        ),
        if (total > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.sm),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: task.doneSubtasks / total,
                minHeight: 5,
                backgroundColor: context.colors.outlineVariant,
              ),
            ),
          ),
        for (final (i, subtask) in task.subtasks.indexed)
          Row(
            children: [
              Checkbox(
                value: subtask.done,
                semanticLabel: subtask.title,
                onChanged: (_) => cubit.update(task.toggleSubtask(i)),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => cubit.update(task.toggleSubtask(i)),
                  child: Text(
                    subtask.title,
                    style: context.text.bodyLarge?.copyWith(
                      color: subtask.done
                          ? context.colors.onSurfaceVariant
                          : null,
                      decoration: subtask.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove ${subtask.title}',
                onPressed: () => cubit.update(task.removeSubtask(i)),
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        const SizedBox(height: Gap.sm),
        InlineInput(
          hint: 'Add a subtask',
          tooltip: 'Add subtask',
          onSubmit: (title) => cubit.update(
            task.copyWith(
              subtasks: [
                ...task.subtasks,
                Subtask(title: title),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
