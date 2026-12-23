import 'package:subtrack/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/prefs_cubit.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import 'cards_page.dart';
import 'review_page.dart';
import 'subscription_detail_page.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watchAlerts();
    final cubit = context.read<PrefsCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          if (alerts.isNotEmpty)
            TextButton(
              onPressed: () {
                final before = cubit.state;
                cubit.dismiss(alerts.map((a) => a.id));
                context.undoable('Alerts cleared', () => cubit.save(before));
              },
              child: const Text('Clear all'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'Nothing to worry about',
              message:
                  'Renewals, ending trials, price rises and expiring cards show up here.',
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

  final SubAlert alert;

  @override
  Widget build(BuildContext context) {
    final name = alert.subscription?.name ?? '';
    final amount = context.money(alert.amount);
    final when = alert.date == null ? '' : inDays(alert.date!);
    final error = context.colors.error;
    final (icon, color, title, body) = switch (alert.kind) {
      AlertKind.trialEnds => (
        Icons.hourglass_bottom_rounded,
        error,
        '$name trial ends $when',
        'Then $amount is charged. Cancel before if you do not want it.',
      ),
      AlertKind.cardFails => (
        Icons.credit_card_off_rounded,
        error,
        '${alert.card!.label} expires $when',
        '${alert.amount.round()} subscriptions need a new card',
      ),
      AlertKind.overLimit => (
        Icons.speed_rounded,
        error,
        '$amount over your monthly limit',
        'See what you hardly use',
      ),
      AlertKind.cancelSoon => (
        Icons.event_busy_rounded,
        const Color(0xFFEA8A00),
        'Cancel $name $when at the latest',
        'After that another $amount is due',
      ),
      AlertKind.renewal => (
        Icons.autorenew_rounded,
        context.colors.primary,
        '$name renews $when',
        '$amount will be charged',
      ),
      AlertKind.priceRise => (
        Icons.trending_up_rounded,
        const Color(0xFFEA8A00),
        '$name got $amount more expensive',
        'Since ${Fmt.date(alert.date!)}',
      ),
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(switch (alert.kind) {
        AlertKind.cardFails => const CardsPage(),
        AlertKind.overLimit => const ReviewPage(),
        _ => SubscriptionDetailPage(id: alert.subscription!.id),
      }),
      child: Row(
        spacing: 14,
        children: [
          IconBadge(icon, color: color),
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
