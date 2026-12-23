import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../widgets/task_tile.dart';
import '../widgets/visuals.dart';
import 'project_form_page.dart';
import 'task_form_page.dart';

class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key, required this.projectId});

  final String projectId;

  /// Tasks stay without a project; undo assigns them again.
  Future<void> _delete(
    BuildContext context,
    Project project,
    List<FocusTask> own,
  ) async {
    final projects = context.read<CollectionCubit<Project>>();
    final tasks = context.read<CollectionCubit<FocusTask>>();
    context
      ..undoToast('Project deleted, tasks kept', () async {
        await projects.add(project);
        for (final task in own) {
          await tasks.update(task);
        }
      })
      ..pop<void>();
    for (final task in own) {
      await tasks.update(task.copyWith(projectId: () => null));
    }
    await projects.remove(project.id);
  }

  @override
  Widget build(BuildContext context) {
    final project = context.watch<CollectionCubit<Project>>().byId(projectId);
    if (project == null) return const Scaffold();
    final tasks = context
        .watch<CollectionCubit<FocusTask>>()
        .state
        .items
        .where((t) => t.projectId == projectId)
        .toList();
    final ids = {for (final t in tasks) t.id};
    final sessions = context
        .watch<CollectionCubit<FocusSession>>()
        .state
        .items
        .where((s) => ids.contains(s.taskId))
        .toList();
    final now = DateTime.now();
    final monday = startOfWeek(now);
    final weeks = [
      for (var i = 5; i >= 0; i--)
        DateTime(monday.year, monday.month, monday.day - 7 * i),
    ];
    int minutesFrom(DateTime week) {
      final end = DateTime(week.year, week.month, week.day + 7);
      return sessions
          .where(
            (s) => !s.startedAt.isBefore(week) && s.startedAt.isBefore(end),
          )
          .fold(0, (sum, s) => sum + s.minutes);
    }

    final thisWeek = minutesFrom(monday);
    final total = sessions.fold<int>(0, (sum, s) => sum + s.minutes);
    final color = Color(project.color);
    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        actions: [
          IconButton(
            tooltip: 'Edit project',
            onPressed: () =>
                context.push<void>(ProjectFormPage(project: project)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete project',
            onPressed: () => _delete(context, project, tasks),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_project_task',
        tooltip: 'New task',
        onPressed: () => context.push<void>(TaskFormPage(projectId: projectId)),
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          Row(
            children: [
              ProgressRing(
                value: project.weeklyGoal == 0
                    ? 0
                    : thisWeek / project.weeklyGoal,
                size: 104,
                thickness: 11,
                color: color,
                child: Text(
                  project.weeklyGoal == 0
                      ? formatMinutes(thisWeek)
                      : Fmt.percent(thisWeek / project.weeklyGoal),
                  style: context.text.titleLarge,
                ),
              ),
              const SizedBox(width: Gap.xl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatMinutes(thisWeek)} this week',
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (project.weeklyGoal > 0)
                          'Goal ${formatMinutes(project.weeklyGoal)}',
                        '${formatMinutes(total)} in total',
                      ].join('\n'),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader('Last six weeks'),
          AppCard(
            child: BarChart(
              height: 130,
              color: color,
              highlight: 5,
              format: (v) => formatMinutes(v.toInt()),
              points: [
                for (final week in weeks)
                  ChartPoint(
                    Fmt.pattern('d MMM', week),
                    minutesFrom(week).toDouble(),
                  ),
              ],
            ),
          ),
          SectionHeader('Tasks (${tasks.length})'),
          if (tasks.isEmpty)
            const AppCard(child: Text('Add the first task of this project.')),
          for (final task in [
            ...tasks.where((t) => !t.done),
            ...tasks.where((t) => t.done),
          ])
            TaskTile(task: task, showProject: false),
        ],
      ),
    );
  }
}
