import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/order.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'order_detail_page.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders')),
    body: CollectionView<Order>(
      empty: const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Receipts, payments and returns will be kept here.',
      ),
      builder: (context, orders) {
        final sorted = [...orders]
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _OrderCard(sorted[index]),
        );
      },
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final match = order.lines.fold<double>(
      0,
      (sum, line) =>
          sum +
          (order.priceMatchFor(line, gadgets.byId(line.gadgetId), now) ?? 0),
    );
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(OrderDetailPage(orderId: order.id)),
      child: Row(
        spacing: Gap.md,
        children: [
          ProductThumb(gadgetId: order.lines.first.gadgetId, size: 68),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.lines.map((l) => l.name).join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${Fmt.date(order.placedAt)}, ${Fmt.money(order.total)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  match > 0
                      ? '${Fmt.money(match)} back to claim'
                      : order.isCancelled
                      ? 'Cancelled'
                      : order.stageAt(now).label,
                  style: context.text.titleSmall?.copyWith(
                    color: match > 0
                        ? goodColor(context)
                        : context.colors.primary,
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
