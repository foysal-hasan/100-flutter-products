import 'package:nestling/core/core.dart';

import '../../domain/order.dart';
import '../home_desk.dart';
import '../widgets/room_scene.dart';
import 'order_detail_page.dart';

/// Status of [order] in a few words.
String orderStatus(Order order, DateTime now) => order.isCancelled
    ? 'Cancelled'
    : order.isDeliveredAt(now)
    ? 'Delivered ${Fmt.date(order.deliveryDay)}'
    : '${Fmt.weekday(order.deliveryDay)}, ${order.window.label}';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders')),
    body: CollectionView<Order>(
      empty: const EmptyState(
        icon: Icons.local_shipping_outlined,
        title: 'No orders yet',
        message: 'Deliveries, changes and returns will be kept here.',
      ),
      builder: (context, orders) {
        final catalog = watchCatalog(context);
        final sorted = [...orders]
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final order = sorted[index];
            return AppCard(
              padding: const EdgeInsets.all(12),
              onTap: () =>
                  context.push<void>(OrderDetailPage(orderId: order.id)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 120,
                    child: RoomScene(
                      [
                        for (final line in order.lines.take(4))
                          ?catalog[line.furnitureId],
                      ],
                      radius: 14,
                      finishes: {
                        for (final line in order.lines)
                          line.furnitureId: line.finish,
                      },
                    ),
                  ),
                  const SizedBox(height: Gap.md),
                  Text(
                    order.lines.map((l) => l.name).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          orderStatus(order, DateTime.now()),
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        Fmt.money(order.total),
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}
