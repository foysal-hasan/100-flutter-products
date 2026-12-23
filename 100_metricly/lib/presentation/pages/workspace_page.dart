import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/library.dart';
import '../board.dart';
import 'alerts_page.dart';
import 'audit_page.dart';
import 'explore_page.dart';
import 'goals_page.dart';
import 'notes_page.dart';
import 'report_page.dart';

/// Saved reports, and the way to goals, alerts, notes and the audit trail.
class WorkspacePage extends StatefulWidget {
  const WorkspacePage({super.key});

  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final query = _search.text.trim().toLowerCase();
    final reports = context
        .watch<CollectionCubit<SavedReport>>()
        .items
        .where(
          (r) => '${r.name} ${r.owner} ${r.query.summary}'
              .toLowerCase()
              .contains(query),
        )
        .toList();
    final links = [
      (
        'Goals',
        Icons.flag_circle_outlined,
        context.watch<CollectionCubit<Goal>>().items.length,
        const GoalsPage(),
      ),
      (
        'Alerts',
        Icons.notifications_active_outlined,
        board.rules.length,
        const AlertsPage(startWithRules: true),
      ),
      (
        'Notes',
        Icons.sticky_note_2_outlined,
        context.watch<CollectionCubit<Annotation>>().items.length,
        const NotesPage(),
      ),
      if (board.can(Permission.seeAudit))
        ('Audit', Icons.history_rounded, null, const AuditPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Workspace')),
      floatingActionButton: board.can(Permission.editReports)
          ? FloatingActionButton.extended(
              heroTag: 'new_report',
              onPressed: () => context.push<void>(const ExplorePage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Report'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          Row(
            spacing: 8,
            children: [
              for (final (label, icon, count, page) in links)
                Expanded(
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                    onTap: () => context.push<void>(page),
                    child: Column(
                      spacing: 6,
                      children: [
                        Icon(icon, color: context.colors.primary),
                        FittedBox(
                          child: Text(
                            count == null ? label : '$label $count',
                            style: context.text.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SectionHeader('Reports'),
          SearchField(
            controller: _search,
            hint: 'Name, metric or owner',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Gap.md),
          if (reports.isEmpty)
            EmptyState(
              icon: Icons.bookmark_outline_rounded,
              title: query.isEmpty ? 'No saved reports' : 'No report found',
              message: query.isEmpty
                  ? 'Build one in Explore, then save it.'
                  : null,
              actionLabel: query.isEmpty ? null : 'Clear search',
              onAction: () => setState(_search.clear),
            ),
          for (final r in reports)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ReportCard(r),
            ),
        ],
      ),
    );
  }
}
