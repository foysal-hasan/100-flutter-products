import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../../domain/pet.dart';
import '../pet_actions.dart';
import 'task_sheet.dart';

/// A care task with a one-tap check.
class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, this.pet});

  final CareTask task;

  /// Shown in the subtitle when the list mixes pets.
  final Pet? pet;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = DueGroup.of(task.due, now) == DueGroup.overdue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        onTap: () => showTaskSheet(context, petId: task.petId, editing: task),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: task.type.color.withValues(alpha: 0.13),
              child: Icon(task.type.icon, size: 20, color: task.type.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        if (pet != null) TextSpan(text: '${pet!.name} · '),
                        TextSpan(
                          text: dueLabel(task.due, now),
                          style: TextStyle(
                            color: isOverdue ? context.colors.error : null,
                            fontWeight: isOverdue ? FontWeight.w700 : null,
                          ),
                        ),
                        if (task.repeats)
                          TextSpan(text: ' · every ${task.everyDays} days'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Mark ${task.title} done',
              onPressed: () => context.completeTask(task),
              icon: Icon(
                Icons.radio_button_unchecked_rounded,
                size: 28,
                color: context.colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
