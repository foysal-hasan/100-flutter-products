import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../pages/task_detail_page.dart';
import 'reschedule_sheet.dart';
import 'task_actions.dart';

extension PriorityColor on TaskPriority {
  Color get color => switch (this) {
    TaskPriority.high => const Color(0xFFE5484D),
    TaskPriority.medium => const Color(0xFFD97706),
    TaskPriority.low => const Color(0xFF3B82F6),
    TaskPriority.none => const Color(0xFF8B8D98),
  };
}

extension ReadableColor on BuildContext {
  /// Lightens user-chosen colours so that text in them stays legible on dark.
  Color readable(Color color) => Theme.of(this).brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.4)!
      : color;
}

class TaskCheck extends StatelessWidget {
  const TaskCheck({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tone = task.isDone ? context.colors.primary : task.priority.color;
    return IconButton(
      tooltip: task.isDone ? 'Reopen task' : 'Complete task',
      onPressed: () => context.toggleTask(task),
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tone.withValues(alpha: task.isDone ? 1 : 0.1),
          border: Border.all(color: tone, width: 2),
        ),
        child: task.isDone
            ? Icon(
                Icons.check_rounded,
                size: 14,
                color: context.colors.onPrimary,
              )
            : null,
      ),
    );
  }
}

/// List entry of a task. Swipe right to complete, left to reschedule.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    this.showDate = false,
    this.showProject = true,
  });

  final Task task;
  final bool showDate;
  final bool showProject;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.sm),
    child: Dismissible(
      key: ValueKey('swipe-${task.id}'),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          context.toggleTask(task);
        } else {
          await showRescheduleSheet(context, task);
        }
        return false;
      },
      background: _SwipeHint(
        color: const Color(0xFF16A34A),
        icon: task.isDone ? Icons.replay_rounded : Icons.check_rounded,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: const _SwipeHint(
        color: Color(0xFFD97706),
        icon: Icons.event_repeat_rounded,
        alignment: Alignment.centerRight,
      ),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(4, 8, 14, 10),
        onTap: () => context.push<void>(TaskDetailPage(taskId: task.id)),
        child: Row(
          children: [
            TaskCheck(task: task),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontSize: 15,
                      color: task.isDone
                          ? context.colors.onSurfaceVariant
                          : null,
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  _Meta(
                    task: task,
                    showDate: showDate,
                    showProject: showProject,
                  ),
                ],
              ),
            ),
            if (task.estimate > 0) ...[
              const SizedBox(width: Gap.sm),
              Text(
                formatMinutes(task.estimate),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.task,
    required this.showDate,
    required this.showProject,
  });

  final Task task;
  final bool showDate;
  final bool showProject;

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>();
    final labels = context.watch<CollectionCubit<Label>>();
    final project = task.projectId == null
        ? null
        : projects.byId(task.projectId!);
    final muted = context.colors.onSurfaceVariant;
    final overdue = task.isOverdue(DateTime.now());
    final due = task.due;
    final when = [
      if (due != null && (showDate || overdue)) Fmt.dayMonth(due),
      if (due != null && task.hasTime) Fmt.time(due),
    ].join(', ');
    final entries = [
      if (when.isNotEmpty || task.recurrence != null)
        _MetaItem(
          icon: task.recurrence == null
              ? Icons.event_rounded
              : Icons.repeat_rounded,
          label: when,
          color: overdue ? context.colors.error : muted,
        ),
      if (showProject)
        _MetaItem(
          dot: Color(project?.color ?? 0xFF8B8D98),
          label: project?.name ?? 'Inbox',
          color: muted,
        ),
      if (task.subtasks.isNotEmpty)
        _MetaItem(
          icon: Icons.checklist_rounded,
          label: '${task.doneSubtasks}/${task.subtasks.length}',
          color: muted,
        ),
      if (task.comments.isNotEmpty)
        _MetaItem(
          icon: Icons.chat_bubble_outline_rounded,
          label: '${task.comments.length}',
          color: muted,
        ),
      for (final id in task.labelIds)
        if (labels.byId(id) case final label?)
          _MetaItem(
            label: '@${label.name}',
            color: context.readable(Color(label.color)),
          ),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(spacing: 10, runSpacing: 2, children: entries),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.label,
    required this.color,
    this.icon,
    this.dot,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      if (icon != null) Icon(icon, size: 13, color: color),
      if (dot != null)
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: dot,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      if (label.isNotEmpty)
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: color),
          ),
        ),
    ],
  );
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint({
    required this.color,
    required this.icon,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: Colors.white),
  );
}
