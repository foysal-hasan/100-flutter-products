import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../widgets/project_header.dart';
import '../widgets/task_actions.dart';
import '../widgets/task_row.dart';
import 'project_form_page.dart';
import 'task_form_page.dart';
import 'templates_page.dart';

enum _Action { edit, template, archive, delete }

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  bool _showDone = false;

  Future<void> _delete(Project project, List<Task> tasks) async {
    final confirmed = await context.confirm(
      title: 'Delete project?',
      message: 'Its ${tasks.length} tasks are deleted too.',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    final projectCubit = context.read<CollectionCubit<Project>>();
    final taskCubit = context.read<CollectionCubit<Task>>();
    context
      ..undoToast('Deleted ${project.name}', () async {
        await projectCubit.add(project);
        for (final task in tasks.reversed) {
          await taskCubit.add(task);
        }
      })
      ..pop<void>();
    for (final task in tasks) {
      await taskCubit.remove(task.id);
    }
    await projectCubit.remove(project.id);
  }

  Future<void> _saveTemplate(Project project, List<Task> tasks) async {
    final template = templateFromProject(project, tasks, id: newId());
    await context.read<CollectionCubit<ProjectTemplate>>().add(template);
    if (mounted) context.push<void>(TemplatePage(templateId: template.id));
  }

  void _archive(Project project) {
    final cubit = context.read<CollectionCubit<Project>>()
      ..update(project.copyWith(archived: !project.archived));
    context.undoToast(
      project.archived ? 'Project restored' : 'Project archived',
      () => cubit.update(project),
    );
  }

  void _run(_Action action, Project project, List<Task> tasks) =>
      switch (action) {
        _Action.edit => context.push<void>(ProjectFormPage(project: project)),
        _Action.template => _saveTemplate(project, tasks),
        _Action.archive => _archive(project),
        _Action.delete => _delete(project, tasks),
      };

  @override
  Widget build(BuildContext context) {
    final project = context.watch<CollectionCubit<Project>>().byId(
      widget.projectId,
    );
    if (project == null) return const Scaffold();
    final all = context
        .watch<CollectionCubit<Task>>()
        .state
        .items
        .where((t) => t.projectId == project.id)
        .toList();
    final open = sortTasks(all.where((t) => !t.isDone));
    final done = all.where((t) => t.isDone).toList()
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
    // Tasks whose section was renamed or removed fall back to "General".
    String? sectionOf(Task t) =>
        project.sections.contains(t.section) ? t.section : null;
    final loose = open.where((t) => sectionOf(t) == null).toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<_Action>(
            tooltip: 'Project actions',
            onSelected: (action) => _run(action, project, all),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _Action.edit,
                child: Text('Edit project'),
              ),
              PopupMenuItem(
                value: _Action.template,
                enabled: all.isNotEmpty,
                child: const Text('Save as template'),
              ),
              PopupMenuItem(
                value: _Action.archive,
                child: Text(project.archived ? 'Restore' : 'Archive'),
              ),
              const PopupMenuItem(value: _Action.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
      floatingActionButton: project.archived
          ? null
          : FloatingActionButton(
              heroTag: 'add_in_project',
              tooltip: 'New task',
              onPressed: () =>
                  context.push<void>(TaskFormPage(projectId: project.id)),
              child: const Icon(Icons.add_rounded),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          ProjectHeader(project: project, tasks: all),
          if (loose.isNotEmpty) ...[
            SectionHeader(project.sections.isEmpty ? 'Tasks' : 'General'),
            for (final task in loose) _row(task),
          ],
          for (final section in project.sections) ...[
            SectionHeader(
              section,
              actionLabel: project.archived ? null : 'Add',
              onAction: () => context.push<void>(
                TaskFormPage(projectId: project.id, section: section),
              ),
            ),
            if (!open.any((t) => sectionOf(t) == section))
              Text(
                'No open tasks here.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final task in open.where((t) => sectionOf(t) == section))
              _row(task),
          ],
          if (all.isEmpty)
            const EmptyState(
              icon: Icons.checklist_rounded,
              title: 'No tasks yet',
              message: 'Add the first step with the plus button.',
            ),
          if (done.isNotEmpty) ...[
            SectionHeader(
              'Completed (${done.length})',
              actionLabel: _showDone ? 'Hide' : 'Show',
              onAction: () => setState(() => _showDone = !_showDone),
            ),
            if (_showDone)
              for (final task in done) _row(task),
          ],
        ],
      ),
    );
  }

  Widget _row(Task task) => TaskRow(
    key: ValueKey(task.id),
    task: task,
    showDate: true,
    showProject: false,
  );
}
