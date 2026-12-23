import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../../domain/task_filter.dart';
import 'inbox_page.dart';
import 'labels_page.dart';
import 'logbook_page.dart';
import 'project_form_page.dart';
import 'project_page.dart';
import 'search_page.dart';
import 'templates_page.dart';

class BrowsePage extends StatelessWidget {
  const BrowsePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<CollectionCubit<Task>>().state.items;
    final labels = context.watch<CollectionCubit<Label>>().state.items;
    final filters = context.watch<CollectionCubit<TaskFilter>>().state.items;
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse'),
        actions: [
          IconButton(
            tooltip: 'Search tasks',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: CollectionView<Project>(
        builder: (context, projects) {
          final active = projects.where((p) => !p.archived).toList();
          final archived = projects.where((p) => p.archived).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: _Shortcut(
                      icon: Icons.inbox_rounded,
                      label: 'Inbox',
                      count: tasks.where((t) => t.isInbox && !t.isDone).length,
                      onTap: () => context.push<void>(const InboxPage()),
                    ),
                  ),
                  Expanded(
                    child: _Shortcut(
                      icon: Icons.task_alt_rounded,
                      label: 'Logbook',
                      count: tasks.where((t) => t.isDone).length,
                      onTap: () => context.push<void>(const LogbookPage()),
                    ),
                  ),
                  Expanded(
                    child: _Shortcut(
                      icon: Icons.copy_all_rounded,
                      label: 'Templates',
                      count: context
                          .watch<CollectionCubit<ProjectTemplate>>()
                          .state
                          .items
                          .length,
                      onTap: () => context.push<void>(const TemplatesPage()),
                    ),
                  ),
                ],
              ),
              SectionHeader(
                'Projects',
                actionLabel: 'New',
                onAction: () => context.push<void>(const ProjectFormPage()),
              ),
              if (active.isEmpty)
                const AppCard(
                  child: Text('Create a project to group related tasks.'),
                ),
              for (final project in active)
                _ProjectTile(project: project, tasks: tasks, now: now),
              if (filters.isNotEmpty) ...[
                const SectionHeader('Saved filters'),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final filter in filters)
                        ListTile(
                          leading: Icon(
                            Icons.filter_alt_outlined,
                            color: context.colors.primary,
                          ),
                          title: Text(filter.name),
                          trailing: Text(
                            '${filter.apply(tasks, now).length}',
                            style: context.text.labelLarge,
                          ),
                          onTap: () =>
                              context.push<void>(SearchPage(filter: filter)),
                        ),
                    ],
                  ),
                ),
              ],
              SectionHeader(
                'Labels',
                actionLabel: 'Manage',
                onAction: () => context.push<void>(const LabelsPage()),
              ),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  for (final label in labels)
                    ActionChip(
                      avatar: Icon(
                        Icons.sell_rounded,
                        size: 16,
                        color: Color(label.color),
                      ),
                      label: Text(label.name),
                      onPressed: () => context.push<void>(
                        SearchPage(filter: TaskFilter(labelIds: {label.id})),
                      ),
                    ),
                ],
              ),
              if (archived.isNotEmpty) ...[
                const SectionHeader('Archived'),
                for (final project in archived)
                  _ProjectTile(project: project, tasks: tasks, now: now),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 22, color: context.colors.primary),
            const Spacer(),
            Text('$count', style: context.text.titleLarge),
          ],
        ),
        const SizedBox(height: Gap.md),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.labelLarge,
        ),
      ],
    ),
  );
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({
    required this.project,
    required this.tasks,
    required this.now,
  });

  final Project project;
  final List<Task> tasks;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final own = tasks.where((t) => t.projectId == project.id).toList();
    final open = own.where((t) => !t.isDone).length;
    final late = own.where((t) => t.isOverdue(now)).length;
    final color = Color(project.color);
    final rate = completionRate(own);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.sm),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(ProjectPage(projectId: project.id)),
        child: Row(
          children: [
            ProgressRing(
              value: rate,
              size: 44,
              thickness: 5,
              color: color,
              child: Icon(Icons.folder_rounded, size: 17, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: project.archived ? 'Archived' : '$open open',
                        ),
                        if (late > 0)
                          TextSpan(
                            text: '  ·  $late overdue',
                            style: TextStyle(color: context.colors.error),
                          ),
                        if (project.deadline != null && !project.archived)
                          TextSpan(
                            text:
                                '  ·  ends ${Fmt.dayMonth(project.deadline!)}',
                          ),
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
            Text(
              Fmt.percent(rate),
              style: context.text.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
