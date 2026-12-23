import 'package:budgetbee/core/core.dart';

import '../../domain/alerts.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/kit.dart';
import 'assign_page.dart';
import 'bill_detail_page.dart';
import 'envelope_detail_page.dart';

/// Everything in the budget that needs a decision.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watchAlerts();
    final prefs = context.watch<PrefsCubit>();
    final dismissed = prefs.state.dismissed;
    final open = alerts.where((a) => !dismissed.contains(a.id)).toList();
    final done = alerts.where((a) => dismissed.contains(a.id)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          if (open.isNotEmpty)
            TextButton(
              onPressed: () => prefs.dismiss(open.map((a) => a.id)),
              child: const Text('Clear all'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (open.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: EmptyState(
                icon: Icons.hive_outlined,
                title: 'All in order',
                message:
                    'Overspending, due bills and spare money show up here.',
              ),
            ),
          for (final alert in open)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(alert.id),
                onDismissed: (_) => prefs.dismiss([alert.id]),
                child: _AlertCard(alert: alert),
              ),
            ),
          if (done.isNotEmpty) ...[
            const SectionHeader('Cleared but still true'),
            ListCard(
              children: [
                for (final alert in done)
                  ListTile(
                    title: Text(_title(context, alert)),
                    titleTextStyle: context.text.bodyMedium,
                    trailing: IconButton(
                      tooltip: 'Bring back',
                      onPressed: () => prefs.restore(alert.id),
                      icon: const Icon(Icons.undo_rounded, size: 20),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _title(BuildContext context, BudgetAlert alert) {
  final amount = context.money(alert.amount);
  return switch (alert.kind) {
    AlertKind.overAssigned => 'You assigned $amount you do not have',
    AlertKind.overspent => '${alert.subject} is overspent by $amount',
    AlertKind.billDue => switch (alert.days) {
      < 0 => '${alert.subject} is overdue',
      0 => '${alert.subject} is due today',
      1 => '${alert.subject} is due tomorrow',
      _ => '${alert.subject} is due in ${alert.days} days',
    },
    AlertKind.shortfall => '${alert.subject} is $amount short for its bills',
    AlertKind.low => '${alert.subject} is running low',
    AlertKind.unassigned => '$amount is waiting for a job',
  };
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final BudgetAlert alert;

  @override
  Widget build(BuildContext context) {
    final amount = context.money(alert.amount);
    final (icon, action) = switch (alert.kind) {
      AlertKind.overAssigned => (
        Icons.error_outline_rounded,
        'Take money back from an envelope',
      ),
      AlertKind.overspent => (
        Icons.trending_down_rounded,
        'Cover it from another envelope',
      ),
      AlertKind.billDue => (Icons.event_rounded, 'Pay or skip $amount'),
      AlertKind.shortfall => (
        Icons.event_busy_rounded,
        'Top it up before the bill arrives',
      ),
      AlertKind.low => (Icons.battery_2_bar_rounded, '$amount left this month'),
      AlertKind.unassigned => (
        Icons.savings_outlined,
        'Assign it to your envelopes',
      ),
    };
    final tone = alert.isUrgent ? context.colors.error : context.colors.primary;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(switch (alert) {
        BudgetAlert(:final billId?) => BillDetailPage(id: billId),
        BudgetAlert(:final envelopeId?) => EnvelopeDetailPage(id: envelopeId),
        _ => AssignPage(month: DateTime.now()),
      }),
      child: Row(
        spacing: 14,
        children: [
          IconBadge(icon, color: tone),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_title(context, alert), style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  action,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
