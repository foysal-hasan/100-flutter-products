import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../widgets/quick_add_sheet.dart';
import '../widgets/task_row.dart';

/// Tasks without a project, with one-tap filing.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  Future<void> _file(BuildContext context, Task task) async {
    final cubit = context.read<CollectionCubit<Task>>();
    final project = await context.sheet<Project>((_) => const _ProjectPicker());
    if (project == null) return;
    await cubit.update(task.copyWith(projectId: () => project.id));
    if (context.mounted) context.toast('Moved to ${project.name}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Inbox')),
    floatingActionButton: const QuickAddButton(heroTag: 'add_inbox'),
    body: CollectionView<Task>(
      builder: (context, tasks) {
        final waiting = sortTasks(tasks.where((t) => t.isInbox && !t.isDone));
        if (waiting.isEmpty) {
          return const EmptyState(
            icon: Icons.inbox_rounded,
            title: 'Inbox is empty',
            message: 'Capture ideas quickly and sort them later.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: Text(
                'File each task under a project when you have a minute.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            for (final task in waiting)
              Row(
                children: [
                  Expanded(
                    child: TaskRow(
                      key: ValueKey(task.id),
                      task: task,
                      showDate: true,
                      showProject: false,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.sm),
                    child: IconButton(
                      tooltip: 'Move to project',
                      onPressed: () => _file(context, task),
                      icon: const Icon(Icons.drive_file_move_outline),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    ),
  );
}

class _ProjectPicker extends StatelessWidget {
  const _ProjectPicker();

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>().state.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Move to project', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final project in projects.where((p) => !p.archived))
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Icon(Icons.folder_rounded, color: Color(project.color)),
            title: Text(project.name),
            onTap: () => context.pop(project),
          ),
      ],
    );
  }
}
