import 'package:taskflow/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/planning.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import '../widgets/quick_add_sheet.dart';
import '../widgets/task_row.dart';
import '../widgets/workload_meter.dart';
import 'alerts_page.dart';
import 'plan_day_page.dart';
import 'planner_settings_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: const QuickAddButton(heroTag: 'add_today'),
    body: CollectionView<Task>(
      builder: (context, tasks) {
        final now = DateTime.now();
        final overdue = overdueTasks(tasks, now);
        final overdueIds = {for (final t in overdue) t.id};
        final open = tasksOn(
          tasks,
          now,
        ).where((t) => !t.isDone && !overdueIds.contains(t.id)).toList();
        final done = tasks
            .where((t) => t.completedAt?.isSameDay(now) ?? false)
            .toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            _Header(open: open.length + overdue.length, done: done.length),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: Gap.lg),
                  _PlanCard(tasks: tasks, now: now),
                  if (overdue.isNotEmpty) ...[
                    SectionHeader(
                      'Overdue',
                      actionLabel: 'Move all to today',
                      onAction: () => _moveToToday(context, overdue),
                    ),
                    for (final task in overdue)
                      TaskRow(key: ValueKey(task.id), task: task),
                  ],
                  const SectionHeader('To do'),
                  if (open.isEmpty)
                    const AppCard(
                      child: Text(
                        'Nothing left for today. Plan tomorrow or take a break.',
                      ),
                    ),
                  for (final task in open)
                    TaskRow(key: ValueKey(task.id), task: task),
                  if (done.isNotEmpty) ...[
                    SectionHeader('Completed (${done.length})'),
                    for (final task in done)
                      TaskRow(key: ValueKey(task.id), task: task),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  /// Clears the time as well: a time that already passed would keep the task
  /// overdue.
  Future<void> _moveToToday(BuildContext context, List<Task> tasks) async {
    final cubit = context.read<CollectionCubit<Task>>();
    final today = DateTime.now().dateOnly;
    for (final task in tasks) {
      await cubit.update(task.copyWith(due: () => today, hasTime: false));
    }
    if (context.mounted) context.toast('${tasks.length} moved to today');
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.tasks, required this.now});

  final List<Task> tasks;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final capacity = context.select((PlannerCubit c) => c.state.capacity);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorkloadMeter(load: Workload.of(tasks, now, now, capacity)),
          const SizedBox(height: Gap.md),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.primary.withValues(alpha: 0.12),
              foregroundColor: context.colors.primary,
            ),
            onPressed: () => context.push<void>(const PlanDayPage()),
            icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: const Text('Plan my day'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.open, required this.done});

  final int open;
  final int done;

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final settings = context.watch<PlannerCubit>().state;
    final tasks = context.read<CollectionCubit<Task>>().items;
    final streak = goalStreak(tasks, DateTime.now(), settings.goal);
    final unread = watchAlerts(
      context,
    ).where((a) => !settings.readAlerts.contains(a.id)).length;
    final total = open + done;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 12,
        12,
        22,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF312E81)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.pattern('EEEE, d MMMM', DateTime.now()),
                  style: context.text.titleSmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Notifications',
                color: Colors.white,
                onPressed: () => context.push<void>(const AlertsPage()),
                icon: Badge.count(
                  count: unread,
                  isLabelVisible: unread > 0,
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: () =>
                    context.push<void>(const PlannerSettingsPage()),
                icon: Avatar(name, size: 32, color: Colors.white24),
              ),
            ],
          ),
          Text(
            open == 0
                ? 'All clear, ${name.split(' ').first}'
                : '$open ${open == 1 ? 'task' : 'tasks'} to go',
            style: context.text.headlineLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: Gap.lg),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 8,
                color: const Color(0xFFFBBF24),
                backgroundColor: Colors.white24,
              ),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            [
              '$done of $total done',
              'goal ${settings.goal} a day',
              if (streak > 0) '$streak-day streak',
            ].join('  ·  '),
            style: context.text.bodySmall?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
