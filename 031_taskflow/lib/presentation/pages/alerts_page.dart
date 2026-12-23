import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import 'inbox_page.dart';
import 'project_page.dart';
import 'task_detail_page.dart';
import 'plan_day_page.dart';

extension AlertVisuals on AlertKind {
  String get label => switch (this) {
    AlertKind.overdue => 'Overdue tasks',
    AlertKind.dueSoon => 'Due within two hours',
    AlertKind.overbooked => 'Overbooked days',
    AlertKind.deadline => 'Project deadlines',
    AlertKind.inbox => 'Inbox reminders',
  };

  IconData get icon => switch (this) {
    AlertKind.overdue => Icons.error_outline_rounded,
    AlertKind.dueSoon => Icons.alarm_rounded,
    AlertKind.overbooked => Icons.speed_rounded,
    AlertKind.deadline => Icons.outlined_flag_rounded,
    AlertKind.inbox => Icons.inbox_rounded,
  };

  Color get color => switch (this) {
    AlertKind.overdue => const Color(0xFFE5484D),
    AlertKind.dueSoon => const Color(0xFF4F46E5),
    AlertKind.overbooked => const Color(0xFFD97706),
    AlertKind.deadline => const Color(0xFF0D9488),
    AlertKind.inbox => const Color(0xFF64748B),
  };
}

/// Current alerts without the kinds muted in settings. Rebuilds [context].
List<PlannerAlert> watchAlerts(BuildContext context) {
  final settings = context.watch<PlannerCubit>().state;
  return plannerAlerts(
    tasks: context.watch<CollectionCubit<Task>>().state.items,
    projects: context.watch<CollectionCubit<Project>>().state.items,
    now: DateTime.now(),
    capacity: settings.capacity,
  ).where((a) => !settings.mutedKinds.contains(a.kind)).toList();
}

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  void _open(
    BuildContext context,
    PlannerAlert alert,
    List<PlannerAlert> alerts,
  ) {
    context.read<PlannerCubit>().markRead([alert.id], alerts);
    context.push<void>(switch (alert) {
      PlannerAlert(:final taskId?) => TaskDetailPage(taskId: taskId),
      PlannerAlert(:final projectId?) => ProjectPage(projectId: projectId),
      PlannerAlert(kind: AlertKind.inbox) => const InboxPage(),
      _ => const PlanDayPage(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final alerts = watchAlerts(context);
    final read = context.watch<PlannerCubit>().state.readAlerts;
    final hasUnread = alerts.any((a) => !read.contains(a.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PlannerCubit>().markRead([
                    for (final a in alerts) a.id,
                  ], alerts)
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are on track',
              message: 'Overdue work and tight deadlines will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
              itemBuilder: (context, i) => _AlertTile(
                alert: alerts[i],
                unread: !read.contains(alerts[i].id),
                onTap: () => _open(context, alerts[i], alerts),
              ),
            ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.alert,
    required this.unread,
    required this.onTap,
  });

  final PlannerAlert alert;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: alert.kind.color.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(alert.kind.icon, size: 20, color: alert.kind.color),
        ),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alert.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                alert.body,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (unread)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(left: Gap.sm),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.primary,
            ),
          ),
      ],
    ),
  );
}
