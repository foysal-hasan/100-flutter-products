import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../widgets/comments_section.dart';
import '../widgets/reschedule_sheet.dart';
import '../widgets/subtasks_section.dart';
import '../widgets/task_actions.dart';
import '../widgets/task_row.dart';
import 'inbox_page.dart';
import 'project_page.dart';
import 'search_page.dart';
import 'task_form_page.dart';
import '../../domain/task_filter.dart';

enum _Action { duplicate, delete }

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({super.key, required this.taskId});

  final String taskId;

  void _run(BuildContext context, _Action action, Task task) {
    switch (action) {
      case _Action.duplicate:
        final copy = context.duplicateTask(task);
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute(builder: (_) => TaskDetailPage(taskId: copy.id)),
        );
      case _Action.delete:
        context
          ..deleteTask(task)
          ..pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<CollectionCubit<Task>>().byId(taskId);
    if (task == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit task',
            onPressed: () => context.push<void>(TaskFormPage(task: task)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<_Action>(
            tooltip: 'More actions',
            onSelected: (action) => _run(context, action, task),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _Action.duplicate, child: Text('Duplicate')),
              PopupMenuItem(value: _Action.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: Row(
          children: [
            if (!task.isDone) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showRescheduleSheet(context, task),
                  child: const Text('Reschedule'),
                ),
              ),
              const SizedBox(width: Gap.md),
            ],
            Expanded(
              child: FilledButton(
                onPressed: () => context.toggleTask(task),
                child: FittedBox(
                  child: Text(task.isDone ? 'Reopen task' : 'Mark complete'),
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            task.title,
            style: context.text.headlineSmall?.copyWith(
              decoration: task.isDone ? TextDecoration.lineThrough : null,
            ),
          ),
          if (task.notes.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            Text(
              task.notes,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: Gap.lg),
          _Facts(task: task),
          _LabelRow(task: task),
          SubtasksSection(task: task),
          CommentsSection(task: task),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final project = task.projectId == null
        ? null
        : context.watch<CollectionCubit<Project>>().byId(task.projectId!);
    final due = task.due;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _Fact(
            icon: Icons.folder_rounded,
            color: Color(project?.color ?? 0xFF8B8D98),
            label: 'Project',
            value: [
              project?.name ?? 'Inbox',
              if (project != null) ?task.section,
            ].join(' / '),
            onTap: () => context.push<void>(
              project == null
                  ? const InboxPage()
                  : ProjectPage(projectId: project.id),
            ),
          ),
          _Fact(
            icon: Icons.event_rounded,
            color: task.isOverdue(DateTime.now()) ? context.colors.error : null,
            label: 'Due',
            value: due == null
                ? 'No date'
                : '${Fmt.weekday(due)}${task.hasTime ? ' at ${Fmt.time(due)}' : ''}',
            onTap: () => showRescheduleSheet(context, task),
          ),
          if (task.recurrence != null)
            _Fact(
              icon: Icons.repeat_rounded,
              label: 'Repeats',
              value: task.recurrence!.label,
            ),
          if (task.priority != TaskPriority.none)
            _Fact(
              icon: Icons.flag_rounded,
              color: task.priority.color,
              label: 'Priority',
              value: task.priority.label,
            ),
          if (task.estimate > 0)
            _Fact(
              icon: Icons.timer_outlined,
              label: 'Estimate',
              value: formatMinutes(task.estimate),
            ),
          if (task.completedAt != null)
            _Fact(
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF16A34A),
              label: 'Completed',
              value: Fmt.weekday(task.completedAt!),
            ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 19, color: color ?? context.colors.primary),
          const SizedBox(width: Gap.md),
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
          SizedBox(
            width: 22,
            child: onTap == null
                ? null
                : Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: context.colors.onSurfaceVariant,
                  ),
          ),
        ],
      ),
    ),
  );
}

class _LabelRow extends StatelessWidget {
  const _LabelRow({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Label>>();
    final labels = [for (final id in task.labelIds) ?cubit.byId(id)];
    if (labels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Gap.md),
      child: Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (final label in labels)
            ActionChip(
              avatar: Icon(
                Icons.sell_rounded,
                size: 15,
                color: Color(label.color),
              ),
              label: Text(label.name),
              onPressed: () => context.push<void>(
                SearchPage(filter: TaskFilter(labelIds: {label.id})),
              ),
            ),
        ],
      ),
    );
  }
}
