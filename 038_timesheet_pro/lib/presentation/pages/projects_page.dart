import 'package:timesheet_pro/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/invoice.dart';
import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../widgets/entry_tile.dart';
import '../work_context.dart';
import 'client_form_page.dart';
import 'client_page.dart';
import 'project_form_page.dart';
import 'project_page.dart';
import 'timesheet_settings_page.dart';

/// Projects and clients, with archived projects on request.
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  bool _clients = false;
  bool _archived = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_clients ? 'Clients' : 'Projects'),
      actions: [
        if (!_clients)
          IconButton(
            tooltip: _archived ? 'Show active' : 'Show archived',
            isSelected: _archived,
            onPressed: () => setState(() => _archived = !_archived),
            icon: const Icon(Icons.archive_outlined),
            selectedIcon: const Icon(Icons.archive_rounded),
          ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const TimesheetSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_project',
      onPressed: () => context.push<void>(
        _clients ? const ClientFormPage() : const ProjectFormPage(),
      ),
      icon: const Icon(Icons.add_rounded),
      label: Text(_clients ? 'Client' : 'Project'),
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Projects')),
                ButtonSegment(value: true, label: Text('Clients')),
              ],
              selected: {_clients},
              onSelectionChanged: (s) => setState(() => _clients = s.first),
            ),
          ),
        ),
        Expanded(
          child: _clients
              ? const _ClientList()
              : _ProjectList(archived: _archived),
        ),
      ],
    ),
  );
}

class _ProjectList extends StatelessWidget {
  const _ProjectList({required this.archived});

  final bool archived;

  @override
  Widget build(BuildContext context) => CollectionView<Project>(
    builder: (context, all) {
      final projects = all.where((p) => p.archived == archived).toList();
      if (projects.isEmpty) {
        return EmptyState(
          icon: Icons.work_outline_rounded,
          title: archived ? 'Nothing archived' : 'No projects yet',
          message: archived
              ? 'Finished projects can be archived from their page.'
              : 'Add a project to start tracking.',
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: projects.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _ProjectCard(project: projects[i]),
      );
    },
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final own = context
        .all<TimeEntry>()
        .where((e) => e.projectId == project.id)
        .toList();
    final use = budgetUse(project, own);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      onTap: () => context.push<void>(ProjectPage(projectId: project.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 12, color: Color(project.color)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                project.isBillable
                    ? '${context.money(project.rateCents, whole: project.rateCents % 100 == 0)}/h'
                    : 'Not billable',
                style: context.text.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.find<Client>(project.clientId)?.name ?? 'No client',
                  style: muted,
                ),
              ),
              Text(
                project.isBillable
                    ? '${formatHours(totalTime(own))}, ${context.money(context.earned(own), whole: true)}'
                    : formatHours(totalTime(own)),
                style: muted,
              ),
            ],
          ),
          if (use != null) ...[
            const SizedBox(height: 12),
            BudgetBar(use: use, hours: project.budgetHours!),
          ],
        ],
      ),
    );
  }
}

/// Used share of a project's hours. Changes colour from 80 percent.
class BudgetBar extends StatelessWidget {
  const BudgetBar({super.key, required this.use, required this.hours});

  final double use;
  final int hours;

  @override
  Widget build(BuildContext context) {
    final color = use >= 1
        ? context.colors.error
        : use >= 0.8
        ? const Color(0xFFCA8A04)
        : context.colors.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        LinearProgressIndicator(
          value: use.clamp(0, 1),
          minHeight: 7,
          borderRadius: BorderRadius.circular(4),
          color: color,
          backgroundColor: color.withValues(alpha: 0.14),
        ),
        Text(
          use >= 1
              ? '${((use - 1) * hours).toStringAsFixed(1)}h over the ${hours}h budget'
              : '${Fmt.percent(use)} of ${hours}h used',
          style: context.text.bodySmall?.copyWith(
            color: use >= 1 ? color : context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ClientList extends StatelessWidget {
  const _ClientList();

  @override
  Widget build(BuildContext context) {
    final projects = context.all<Project>();
    final invoices = context.all<Invoice>();
    return CollectionView<Client>(
      empty: const EmptyState(
        icon: Icons.apartment_rounded,
        title: 'No clients yet',
      ),
      builder: (context, clients) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          ListCard(
            children: [
              for (final c in clients)
                ListTile(
                  leading: Avatar(c.name, size: 40),
                  title: Text(c.name),
                  subtitle: Text(
                    countLabel(
                      projects.where((p) => p.clientId == c.id).length,
                      'project',
                    ),
                  ),
                  trailing: Text(
                    context.money(
                      invoices
                          .where((i) => i.clientId == c.id)
                          .fold(0, (sum, i) => sum + i.totalCents),
                      whole: true,
                    ),
                    style: context.text.titleSmall,
                  ),
                  onTap: () => context.push<void>(ClientPage(clientId: c.id)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
