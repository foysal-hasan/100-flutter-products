import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/price_alert.dart';
import '../portfolio_context.dart';
import '../widgets/alert_sheet.dart';
import '../widgets/common.dart';
import 'coin_page.dart';

/// App-bar bell counting alerts that fired and were not reset.
class AlertsButton extends StatelessWidget {
  const AlertsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final fired = context
        .watch<CollectionCubit<PriceAlert>>()
        .items
        .where((a) => a.isEnabled && a.triggeredAt != null)
        .length;
    return IconButton(
      tooltip: 'Alerts',
      onPressed: () => context.push<void>(const AlertsPage()),
      icon: Badge.count(
        count: fired,
        isLabelVisible: fired > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  Future<void> _create(BuildContext context) async {
    final market = context.read<CollectionCubit<Coin>>().items;
    final id = await pickOption<String>(
      context,
      title: 'Alert for which coin?',
      values: [for (final c in market) c.id],
      selected: null,
      labelOf: (id) => market.firstWhere((c) => c.id == id).name,
      leadingOf: (id) =>
          CoinBadge(market.firstWhere((c) => c.id == id), size: 34),
    );
    if (id == null || !context.mounted) return;
    await context.sheet<void>(
      (_) => AlertSheet(coin: market.firstWhere((c) => c.id == id)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Alerts'),
      actions: [
        IconButton(
          tooltip: 'New alert',
          onPressed: () => _create(context),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<PriceAlert>(
      empty: EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'No alerts',
        message: 'Get told when a coin reaches your price or moves sharply.',
        actionLabel: 'Create an alert',
        onAction: () => _create(context),
      ),
      builder: (context, alerts) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          for (final (title, items) in [
            (
              'Reached',
              alerts.where((a) => a.isEnabled && a.triggeredAt != null),
            ),
            ('Watching', alerts.where((a) => a.isWatching)),
            ('Paused', alerts.where((a) => !a.isEnabled)),
          ])
            if (items.isNotEmpty) ...[
              SectionHeader(
                title,
                padding: const EdgeInsets.only(top: 12, bottom: 12),
              ),
              for (final a in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: _AlertCard(a),
                ),
            ],
        ],
      ),
    ),
  );
}

class _AlertCard extends StatelessWidget {
  const _AlertCard(this.alert);

  final PriceAlert alert;

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<CollectionCubit<PriceAlert>>();
    if (!await cubit.remove(alert.id) || !context.mounted) return;
    context.undoable('Alert deleted', () => cubit.add(alert));
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final cubit = context.read<CollectionCubit<PriceAlert>>();
    final price = market.price(alert.coinId);
    final isMove = alert.kind == AlertKind.move;
    final day = market.coin(alert.coinId)?.dayChange(price) ?? 0;
    return AppCard(
      onTap: () => context.push<void>(CoinPage(coinId: alert.coinId)),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      child: Row(
        children: [
          CoinBadge(market.coin(alert.coinId), size: 40),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${alert.coinId} ${alert.kind.label.toLowerCase()} '
                  '${isMove ? '${formatPercent(alert.target)}%' : market.money.price(alert.target)}',
                  style: context.text.titleSmall,
                ),
                Muted(
                  alert.triggeredAt != null
                      ? 'Reached ${Fmt.ago(alert.triggeredAt!)}'
                      : isMove
                      ? '${signedPercent(day)} today'
                      : price <= 0
                      ? 'Waiting for a price'
                      : '${Fmt.percent((alert.target / price - 1).abs(), decimals: 1)} away',
                ),
              ],
            ),
          ),
          if (alert.isEnabled && alert.triggeredAt != null)
            TextButton(
              onPressed: () => cubit.update(alert.enabled(true)),
              child: const Text('Reset'),
            )
          else
            Switch(
              value: alert.isEnabled,
              onChanged: (value) => cubit.update(alert.enabled(value)),
            ),
          IconButton(
            tooltip: 'Delete alert',
            onPressed: () => _delete(context),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }

  static String formatPercent(double v) =>
      v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
}
