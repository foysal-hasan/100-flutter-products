import 'package:plantora/core/core.dart';

import '../../domain/order.dart';
import '../widgets/product_thumb.dart';
import 'order_detail_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders')),
    body: CollectionView<Order>(
      empty: const EmptyState(
        icon: Icons.local_shipping_outlined,
        title: 'No orders yet',
        message: 'Your deliveries and guarantees will be listed here.',
      ),
      builder: (context, orders) {
        final now = DateTime.now();
        final sorted = [...orders]
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        final open = sorted
            .where((o) => !o.isCancelled && !o.isDeliveredAt(now))
            .toList();
        final past = sorted.where((o) => !open.contains(o)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            for (final (title, items) in [
              ('On the way', open),
              ('Earlier', past),
            ])
              if (items.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.symmetric(vertical: Gap.md),
                ),
                for (final order in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OrderCard(order),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

/// Status of [order] in a few words.
String orderStatus(Order order, DateTime now) {
  if (order.isCancelled) return 'Cancelled';
  if (!order.isDeliveredAt(now)) {
    return '${order.stageAt(now).label}, arrives '
        '${Fmt.weekday(order.deliveryDay)}';
  }
  final waiting = order.lines.where((l) => order.canPlant(l, now)).length;
  if (waiting > 0 && now.isBefore(order.guaranteedUntil)) {
    return 'Delivered, guaranteed until ${Fmt.dayMonth(order.guaranteedUntil)}';
  }
  return 'Delivered ${Fmt.date(order.deliveryDay)}';
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: () => context.push<void>(OrderDetailPage(orderId: order.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: Gap.sm,
          children: [
            for (final line in order.lines.take(4))
              ProductThumb(productId: line.productId, size: 54),
            Expanded(
              child: Text(
                Fmt.money(order.total),
                textAlign: TextAlign.end,
                maxLines: 1,
                style: context.text.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        Text(
          order.lines.map((l) => l.name).join(', '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        Text(
          orderStatus(order, DateTime.now()),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
