import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../cubits/timer_cubit.dart';
import '../widgets/clock_panel.dart';
import '../widgets/entry_tile.dart';
import '../widgets/timer_sheet.dart';
import '../work_context.dart';
import 'alerts_page.dart';
import 'entries_page.dart';

class TimerPage extends StatelessWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountCubit>().state.user;
    final alerts = context.alerts.length;
    final entries = context.all<TimeEntry>();
    final today = entriesOn(DateTime.now(), entries).reversed.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          user == null
              ? 'Timesheet Pro'
              : 'Hello, ${user.name.split(' ').first}',
        ),
        actions: [
          IconButton(
            tooltip: 'All entries',
            onPressed: () => context.push<void>(const EntriesPage()),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const AlertsPage()),
            icon: Badge.count(
              count: alerts,
              isLabelVisible: alerts > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Project>(
        empty: const EmptyState(
          icon: Icons.work_outline_rounded,
          title: 'Add a project first',
          message: 'Projects live in the Projects tab.',
        ),
        builder: (context, projects) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const ClockPanel(),
            const SizedBox(height: 12),
            _TargetCard(entries: entries, today: today),
            SectionHeader(
              'Start tracking',
              actionLabel: 'With a note',
              onAction: () => showTimerSheet(context),
            ),
            _ProjectGrid(
              projects: _byRecentUse(
                projects.where((p) => !p.archived).toList(),
                entries,
              ),
            ),
            const SectionHeader('Today'),
            if (today.isEmpty)
              const AppCard(
                child: Text('Nothing logged yet. The first minute counts.'),
              )
            else
              ListCard(
                children: [
                  for (final e in today)
                    EntryTile(
                      entry: e,
                      onContinue: () => context.switchTimer(
                        projectId: e.projectId,
                        task: e.task,
                        note: e.note,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static List<Project> _byRecentUse(
    List<Project> projects,
    List<TimeEntry> entries,
  ) {
    final last = <String, DateTime>{};
    for (final e in entries) {
      final known = last[e.projectId];
      if (known == null || e.start.isAfter(known)) last[e.projectId] = e.start;
    }
    final never = DateTime(0);
    return projects
      ..sort((a, b) => (last[b.id] ?? never).compareTo(last[a.id] ?? never));
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.entries, required this.today});

  final List<TimeEntry> entries;
  final List<TimeEntry> today;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final week = entriesInWeek(
      entries,
      weekStart(DateTime.now(), firstDay: prefs.weekStart),
    );
    final total = totalTime(week);
    final ratio = total.inMinutes / (prefs.weeklyTarget * 60);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final (label, value) in [
                ('Today', formatHours(totalTime(today))),
                ('This week', formatHours(total)),
                (
                  'Week value',
                  context.money(context.earned(week), whole: true),
                ),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      Text(value, style: context.text.titleMedium),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: ratio.clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: context.colors.primary.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 6),
          Text(
            ratio >= 1
                ? 'Weekly target of ${prefs.weeklyTarget}h reached'
                : '${Fmt.percent(ratio)} of your ${prefs.weeklyTarget}h target',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    final runningId = context.watch<TimerCubit>().state?.projectId;
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        mainAxisExtent: 64,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      children: [
        for (final p in projects)
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onTap: () =>
                context.switchTimer(projectId: p.id == runningId ? null : p.id),
            child: Row(
              children: [
                Icon(
                  p.id == runningId
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_outline_rounded,
                  size: 28,
                  color: Color(p.color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(height: 1.2),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
