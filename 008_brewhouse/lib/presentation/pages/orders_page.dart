import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/menu_item.dart';
import '../../domain/pickup_order.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/drink_art.dart';
import 'order_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  static const _anywhere = 'All stores';

  String _store = _anywhere;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders')),
    body: CollectionView<PickupOrder>(
      empty: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Your pickups and receipts will be here.',
        actionLabel: 'See the menu',
        onAction: () => AppShell.goTo(context, 1),
      ),
      builder: (context, orders) {
        final now = Clock.now();
        final visible =
            orders
                .where((o) => _store == _anywhere || o.storeName == _store)
                .toList()
              ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        final active = visible.where((o) => o.stageAt(now).isActive).toList();
        final past = visible.where((o) => !o.stageAt(now).isActive).toList();
        final thisMonth = past.where(
          (o) =>
              o.cancelledAt == null &&
              o.placedAt.year == now.year &&
              o.placedAt.month == now.month,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            ChoiceChips<String>(
              values: [
                _anywhere,
                ...{for (final o in orders) o.storeName},
              ],
              selected: _store,
              onSelected: (v) => setState(() => _store = v),
            ),
            if (active.isNotEmpty) ...[
              const SectionHeader('On the way'),
              for (final o in active) _OrderCard(o),
            ],
            if (past.isNotEmpty) ...[
              const SectionHeader(
                'Past pickups',
                padding: EdgeInsets.only(top: 20, bottom: 2),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Text(
                  '${countLabel(thisMonth.length, 'visit')} and '
                  '${usd(thisMonth.fold(0, (sum, o) => sum + o.total))} '
                  'this month',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              for (final o in past) _OrderCard(o),
            ],
          ],
        );
      },
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final PickupOrder order;

  @override
  Widget build(BuildContext context) {
    final stage = order.stageAt(Clock.now());
    final item = context.select(
      (CollectionCubit<MenuItem> c) => c.byId(order.lines.first.itemId),
    );
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push<void>(OrderPage(id: order.id)),
        child: Row(
          spacing: Gap.md,
          children: [
            if (item != null)
              SizedBox.square(
                dimension: 70,
                child: ItemArt(
                  item,
                  config: order.lines.first.config,
                  radius: 16,
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    order.lines
                        .map(
                          (l) => l.quantity == 1
                              ? l.name
                              : '${l.quantity} ${l.name}',
                        )
                        .join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${order.storeName}, ${dayLabel(order.placedAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  Text(
                    order.usedPass
                        ? 'Covered by your pass'
                        : order.usedReward
                        ? 'Free drink used'
                        : order.payment.label,
                    style: muted,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(usd(order.total), style: context.text.titleSmall),
                const SizedBox(height: 4),
                if (stage == OrderStage.collected)
                  IconButton(
                    tooltip: 'Order ${order.code} again',
                    visualDensity: VisualDensity.compact,
                    color: context.colors.primary,
                    onPressed: () => context.orderAgain(order),
                    icon: const Icon(Icons.replay_rounded, size: 20),
                  )
                else
                  Pill(
                    switch (stage) {
                      OrderStage.cancelled => 'Cancelled',
                      OrderStage.ready => 'Ready',
                      OrderStage.brewing => 'Brewing',
                      _ => 'Received',
                    },
                    color: stage == OrderStage.cancelled
                        ? context.colors.onSurfaceVariant
                        : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
