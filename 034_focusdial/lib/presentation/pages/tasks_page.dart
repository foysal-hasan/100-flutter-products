import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../widgets/task_tile.dart';
import '../widgets/visuals.dart';
import 'project_form_page.dart';
import 'project_page.dart';
import 'task_form_page.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String _query = '';
  bool _showDone = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tasks'),
      actions: [
        IconButton(
          tooltip: 'New project',
          onPressed: () => context.push<void>(const ProjectFormPage()),
          icon: const Icon(Icons.create_new_folder_outlined),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      heroTag: 'add_task',
      tooltip: 'New task',
      onPressed: () => context.push<void>(const TaskFormPage()),
      child: const Icon(Icons.add_rounded),
    ),
    body: CollectionView<FocusTask>(
      empty: const EmptyState(
        icon: Icons.checklist_rounded,
        title: 'No tasks yet',
        message: 'Add what you want to focus on.',
      ),
      builder: (context, tasks) {
        final text = _query.trim().toLowerCase();
        final found = tasks
            .where((t) => '${t.title} ${t.notes}'.toLowerCase().contains(text))
            .toList();
        final open = found.where((t) => !t.done).toList();
        final done = found.where((t) => t.done).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            const _ProjectStrip(),
            const SizedBox(height: Gap.lg),
            SearchField(
              hint: 'Search tasks',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Gap.lg),
            if (found.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching tasks',
              ),
            for (final task in open) TaskTile(task: task),
            if (done.isNotEmpty) ...[
              SectionHeader(
                'Finished (${done.length})',
                actionLabel: _showDone ? 'Hide' : 'Show',
                onAction: () => setState(() => _showDone = !_showDone),
              ),
              if (_showDone)
                for (final task in done) TaskTile(task: task),
            ],
          ],
        );
      },
    ),
  );
}

/// Projects with this week's progress.
class _ProjectStrip extends StatelessWidget {
  const _ProjectStrip();

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>().state.items;
    if (projects.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 122,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: projects.length,
        separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
        itemBuilder: (context, i) => _ProjectCard(project: projects[i]),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<CollectionCubit<FocusTask>>();
    final week = startOfWeek(DateTime.now());
    final minutes = context
        .watch<CollectionCubit<FocusSession>>()
        .state
        .items
        .where(
          (s) =>
              !s.startedAt.isBefore(week) &&
              tasks.byId(s.taskId ?? '')?.projectId == project.id,
        )
        .fold<int>(0, (sum, s) => sum + s.minutes);
    final color = Color(project.color);
    return SizedBox(
      width: 152,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(ProjectPage(projectId: project.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: Gap.sm,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(formatMinutes(minutes), style: context.text.titleLarge),
            Text(
              project.weeklyGoal == 0
                  ? 'this week'
                  : 'of ${formatMinutes(project.weeklyGoal)} this week',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(color: context.muted),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: project.weeklyGoal == 0
                  ? 0
                  : (minutes / project.weeklyGoal).clamp(0, 1),
              minHeight: 5,
              color: color,
              backgroundColor: context.colors.outlineVariant,
              borderRadius: BorderRadius.circular(5),
            ),
          ],
        ),
      ),
    );
  }
}
