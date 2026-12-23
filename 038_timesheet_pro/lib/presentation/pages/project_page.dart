import 'package:timesheet_pro/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/expense.dart';
import '../../domain/project.dart';
import '../../domain/report.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../widgets/entry_tile.dart';
import '../work_context.dart';
import 'client_page.dart';
import 'entry_editor_page.dart';
import 'expense_form_page.dart';
import 'project_form_page.dart';
import 'projects_page.dart';

/// Budget, trend, tasks and recent work of one project.
class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key, required this.projectId});

  final String projectId;

  void _archive(BuildContext context, Project project) {
    final cubit = context.read<CollectionCubit<Project>>()
      ..update(project.copyWith(archived: !project.archived));
    context.undoable(
      project.archived ? 'Project is active again' : 'Project archived',
      () => cubit.update(project),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = context.find<Project>(projectId);
    if (project == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.work_off_outlined,
          title: 'This project was removed',
        ),
      );
    }
    final prefs = context.prefs;
    final entries =
        context.all<TimeEntry>().where((e) => e.projectId == projectId).toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final expenses = context
        .all<Expense>()
        .where((e) => e.projectId == projectId)
        .toList();
    final client = context.find<Client>(project.clientId);
    final use = budgetUse(project, entries);
    final thisWeek = weekStart(DateTime.now(), firstDay: prefs.weekStart);
    final tasks = reportRows(
      entries,
      group: ReportGroup.task,
      projects: [project],
      clients: const [],
      rounding: prefs.rounding,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        actions: [
          IconButton(
            tooltip: project.archived ? 'Unarchive' : 'Archive',
            onPressed: () => _archive(context, project),
            icon: Icon(
              project.archived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Edit project',
            onPressed: () =>
                context.push<void>(ProjectFormPage(project: project)),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      floatingActionButton: project.archived
          ? null
          : FloatingActionButton.extended(
              heroTag: 'track_project',
              onPressed: () {
                context.switchTimer(projectId: projectId);
                context.toast('Timer started for ${project.name}');
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start timer'),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          Row(
            spacing: 8,
            children: [
              if (client != null)
                ActionChip(
                  avatar: const Icon(Icons.apartment_rounded, size: 18),
                  label: Text(client.name),
                  onPressed: () =>
                      context.push<void>(ClientPage(clientId: client.id)),
                ),
              Pill(
                project.isBillable
                    ? '${context.money(project.rateCents)}/h'
                    : 'Not billable',
                color: Color(project.color),
              ),
              if (project.archived)
                Pill('Archived', color: context.colors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Tracked',
                  value: formatHours(totalTime(entries)),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Unbilled',
                  value: context.money(
                    context.earned(entries.where((e) => !e.isInvoiced)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (use != null) ...[
                  BudgetBar(use: use, hours: project.budgetHours!),
                  const Divider(height: 28),
                ],
                Text('Hours per week', style: context.text.titleSmall),
                const SizedBox(height: 12),
                BarChart(
                  height: 120,
                  color: Color(project.color),
                  highlight: 5,
                  format: (v) => v == 0 ? '' : v.toStringAsFixed(1),
                  points: [
                    for (var i = 5; i >= 0; i--)
                      ChartPoint(
                        Fmt.dayMonth(addDays(thisWeek, -i * 7)),
                        totalTime(
                              entriesInWeek(entries, addDays(thisWeek, -i * 7)),
                            ).inMinutes /
                            60,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (tasks.isNotEmpty) ...[
            const SectionHeader('Tasks'),
            ListCard(
              children: [
                for (final t in tasks)
                  ListTile(
                    dense: true,
                    title: Text(t.label, style: context.text.titleSmall),
                    subtitle: t.cents == 0
                        ? null
                        : Text(context.money(t.cents)),
                    trailing: Text(
                      formatHours(t.time),
                      style: context.text.titleSmall,
                    ),
                  ),
              ],
            ),
          ],
          SectionHeader(
            'Expenses',
            actionLabel: project.archived ? null : 'Add',
            onAction: () =>
                context.push<void>(ExpenseFormPage(projectId: projectId)),
          ),
          if (expenses.isEmpty)
            const AppCard(child: Text('No expenses'))
          else
            ListCard(
              children: [
                for (final e in expenses)
                  ListTile(
                    title: Text(e.description),
                    subtitle: Text(
                      '${Fmt.date(e.date)}${e.isInvoiced ? ', invoiced' : ''}',
                    ),
                    trailing: Text(context.money(e.cents)),
                    onTap: () =>
                        context.push<void>(ExpenseFormPage(expense: e)),
                  ),
              ],
            ),
          SectionHeader(
            'Recent time',
            actionLabel: project.archived ? null : 'Add',
            onAction: () =>
                context.push<void>(EntryEditorPage(projectId: projectId)),
          ),
          if (entries.isEmpty)
            const AppCard(child: Text('No time logged yet'))
          else
            ListCard(
              children: [for (final e in entries.take(8)) EntryTile(entry: e)],
            ),
        ],
      ),
    );
  }
}
