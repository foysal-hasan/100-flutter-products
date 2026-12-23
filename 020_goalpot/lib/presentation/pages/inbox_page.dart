import 'package:goalpot/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/prefs_cubit.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import 'goal_detail_page.dart';
import 'what_if_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watchAlerts();
    final cubit = context.read<PrefsCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('News'),
        actions: [
          if (alerts.isNotEmpty)
            TextButton(
              onPressed: () {
                final before = cubit.state;
                cubit.dismiss(alerts.map((a) => a.id));
                context.undoable('News cleared', () => cubit.save(before));
              },
              child: const Text('Clear all'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are up to date',
              message: 'Milestones, autosaves and close dates show up here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                for (final alert in alerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey(alert.id),
                      onDismissed: (_) => cubit.dismiss([alert.id]),
                      child: _AlertCard(alert: alert),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final PotAlert alert;

  @override
  Widget build(BuildContext context) {
    final name = alert.goal.name;
    final amount = context.money(alert.amount);
    final (icon, title, body) = switch (alert.kind) {
      AlertKind.full => (
        Icons.celebration_rounded,
        '$name is full',
        '$amount is waiting to be enjoyed',
      ),
      AlertKind.behind => (
        Icons.schedule_rounded,
        '$name is behind plan',
        '$amount a month still gets you there. See your options.',
      ),
      AlertKind.deadline => (
        Icons.flag_rounded,
        '$name: ${timeLeft(alert.date)}',
        '$amount is still missing',
      ),
      AlertKind.milestone => (
        Icons.star_rounded,
        '$name passed ${alert.percent}%',
        'Reached on ${Fmt.date(alert.date)}',
      ),
      AlertKind.autosaved => (
        Icons.bolt_rounded,
        '$amount saved for $name',
        'Autosave on ${Fmt.date(alert.date)}',
      ),
    };
    final warn =
        alert.kind == AlertKind.behind || alert.kind == AlertKind.deadline;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(
        alert.kind == AlertKind.behind
            ? WhatIfPage(goalId: alert.goal.id)
            : GoalDetailPage(id: alert.goal.id),
      ),
      child: Row(
        spacing: 14,
        children: [
          IconBadge(
            icon,
            color: warn ? context.colors.error : potTone(context, alert.goal),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: context.text.titleSmall),
                Text(
                  body,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
