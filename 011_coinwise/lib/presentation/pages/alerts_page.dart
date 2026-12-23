import 'package:coinwise/core/core.dart';

import '../../domain/alerts.dart';
import '../books_context.dart';
import '../cubits/preferences_cubit.dart';
import 'category_page.dart';
import 'entry_page.dart';
import 'recurring_form_page.dart';
import 'wallet_page.dart';

/// App-bar bell with the number of unread alerts.
class AlertsButton extends StatelessWidget {
  const AlertsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watch<ReadAlertsCubit>().state;
    final unread = context
        .watchAlerts()
        .where((a) => !read.contains(a.id))
        .length;
    return IconButton(
      tooltip: 'Alerts',
      onPressed: () => context.push<void>(const AlertsPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// What needs attention right now, derived from budgets, bills and balances.
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watchAlerts();
    final cubit = context.watch<ReadAlertsCubit>();
    final hasUnread = alerts.any((a) => !cubit.state.contains(a.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => cubit.markRead(alerts.map((a) => a.id))
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message:
                  'Budget warnings, due bills and unusual spending show up '
                  'here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
              itemBuilder: (context, i) => _AlertCard(
                alert: alerts[i],
                isRead: cubit.state.contains(alerts[i].id),
              ),
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert, required this.isRead});

  final MoneyAlert alert;
  final bool isRead;

  (IconData, Color, String, String) _style(BuildContext context) {
    final money = context.watchPreferences().money(alert.amount);
    const amber = Color(0xFFD9822B);
    final error = context.colors.error;
    final primary = context.colors.primary;
    return switch (alert.kind) {
      AlertKind.budgetOver => (
        Icons.error_outline_rounded,
        error,
        '${alert.subject} is over budget',
        '$money above the limit with ${alert.days} days to go.',
      ),
      AlertKind.budgetWarning => (
        Icons.track_changes_rounded,
        amber,
        '${alert.subject} is almost used up',
        '$money left for ${alert.days} days.',
      ),
      AlertKind.billOverdue => (
        Icons.schedule_rounded,
        error,
        '${alert.subject} is overdue',
        '$money was due ${Fmt.dayMonth(alert.date)}. Mark it paid or skip it.',
      ),
      AlertKind.billDue => (
        Icons.event_outlined,
        primary,
        alert.days == 0
            ? '${alert.subject} is due today'
            : '${alert.subject} is due in ${alert.days} '
                  '${alert.days == 1 ? 'day' : 'days'}',
        '$money is scheduled.',
      ),
      AlertKind.lowBalance => (
        Icons.account_balance_wallet_outlined,
        amber,
        '${alert.subject} is running low',
        'The balance is $money.',
      ),
      AlertKind.largeExpense => (
        Icons.bolt_rounded,
        amber,
        'Unusually large: ${alert.subject}',
        '$money on ${Fmt.dayMonth(alert.date)}, over three times your usual.',
      ),
    };
  }

  void _open(BuildContext context) {
    context.read<ReadAlertsCubit>().markRead([alert.id]);
    final rule = context
        .readBooks()
        .rules
        .where((r) => r.id == alert.targetId)
        .firstOrNull;
    context.push<void>(switch (alert.kind) {
      AlertKind.budgetOver ||
      AlertKind.budgetWarning => CategoryPage(categoryId: alert.targetId),
      AlertKind.billDue ||
      AlertKind.billOverdue => RecurringFormPage(rule: rule),
      AlertKind.lowBalance => WalletPage(walletId: alert.targetId),
      AlertKind.largeExpense => EntryPage(entryId: alert.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final (icon, tone, title, body) = _style(context);
    return AppCard(
      onTap: () => _open(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: tone),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!isRead)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 5),
              child: Semantics(
                label: 'Unread',
                child: CircleAvatar(
                  radius: 4,
                  backgroundColor: context.colors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
