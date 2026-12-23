import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/loyalty.dart';
import '../../domain/menu_item.dart';
import '../../domain/pickup_order.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/drink_art.dart';
import '../widgets/option_row.dart';
import '../widgets/pickup_ticket.dart';
import '../widgets/price_lines.dart';
import '../widgets/ticker_builder.dart';
import 'item_page.dart';
import 'store_page.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.id});

  final String id;

  Future<void> _cancel(BuildContext context, PickupOrder order) async {
    final confirmed = await context.confirm(
      title: 'Cancel this order?',
      message: order.payment == PaymentMethod.wallet && order.total > 0
          ? '${usd(order.total)} goes back to your Brew card.'
          : 'Nothing will be charged.',
      action: 'Cancel order',
    );
    if (confirmed && context.mounted) await context.cancelOrder(order);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<PickupOrder>>();
    final order = cubit.byId(id);
    if (order == null) return Scaffold(appBar: AppBar());
    final stamps = Loyalty.earned(order);
    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.code}')),
      body: TickerBuilder(
        enabled: order.stageAt(Clock.now()).isActive,
        builder: (context) {
          final now = Clock.now();
          final stage = order.stageAt(now);
          return ListView(
            key: ValueKey(stage.isActive),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              PickupTicket(order: order, stage: stage, now: now),
              const SizedBox(height: Gap.md),
              if (stage == OrderStage.ready)
                FilledButton.icon(
                  onPressed: () =>
                      cubit.update(order.copyWith(collectedAt: now)),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('I have it'),
                ),
              if (order.canCancelAt(now))
                OutlinedButton(
                  onPressed: () => _cancel(context, order),
                  child: const Text('Cancel order'),
                ),
              if (!stage.isActive)
                FilledButton.icon(
                  onPressed: () => context.orderAgain(order),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Order again'),
                ),
              const SizedBox(height: Gap.md),
              OptionGroupCard(
                children: [
                  OptionRow(
                    icon: Icons.storefront_rounded,
                    title: order.storeName,
                    subtitle:
                        '${dayLabel(order.pickupAt)} at '
                        '${Fmt.time(order.pickupAt)}',
                    onTap: () =>
                        context.push<void>(StorePage(id: order.storeId)),
                  ),
                  if (stamps > 0)
                    OptionRow(
                      icon: Icons.stars_rounded,
                      title: '${countLabel(stamps, 'stamp')} earned',
                    ),
                ],
              ),
              const SectionHeader('In this order'),
              Card(
                child: Column(
                  children: [
                    for (final (i, line) in order.lines.indexed) ...[
                      if (i > 0) const Divider(indent: 82),
                      _LineRow(line),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.md,
                  children: [
                    PriceLines(
                      subtotal: order.subtotal,
                      rewardDiscount: order.rewardDiscount,
                      passDiscount: order.passDiscount,
                    ),
                    Text(
                      order.cancelledAt != null
                          ? 'Not charged'
                          : order.payment.label,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.line);

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final item = context.select(
      (CollectionCubit<MenuItem> c) => c.byId(line.itemId),
    );
    return InkWell(
      onTap: item == null
          ? null
          : () => context.push<void>(ItemPage(item: item)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: Gap.md,
          children: [
            SizedBox.square(
              dimension: 58,
              child: item == null
                  ? const Icon(Icons.coffee_outlined)
                  : ItemArt(item, config: line.config, radius: 14),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${line.quantity} x ${line.name}',
                    style: context.text.titleSmall,
                  ),
                  Text(
                    line.summary,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(usd(line.total), style: context.text.titleSmall),
          ],
        ),
      ),
    );
  }
}
