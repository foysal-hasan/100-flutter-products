import 'package:solemate/core/core.dart';

import '../../domain/order.dart';
import '../widgets/product_thumb.dart';
import 'catalog_page.dart';
import 'order_detail_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrderStatus? _status;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders')),
    body: CollectionView<Order>(
      empty: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Orders you place appear here with live status.',
        actionLabel: 'Browse sneakers',
        onAction: () => context.push<void>(const CatalogPage()),
      ),
      builder: (context, orders) {
        final now = DateTime.now();
        final shown =
            orders
                .where((o) => _status == null || o.statusAt(now) == _status)
                .toList()
              ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceChips<OrderStatus?>(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              values: const [null, ...OrderStatus.values],
              selected: _status,
              labelOf: (status) => status?.label ?? 'All',
              onSelected: (status) => setState(() => _status = status),
            ),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(
                      icon: Icons.filter_list_off_rounded,
                      title: 'None with this status',
                      actionLabel: 'Show all orders',
                      onAction: () => setState(() => _status = null),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: Gap.md),
                      itemBuilder: (context, index) => _OrderCard(shown[index]),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class OrderPill extends StatelessWidget {
  const OrderPill(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = order.statusAt(now);
    return Pill(
      status == OrderStatus.active ? order.stageAt(now).label : status.label,
      color: switch (status) {
        OrderStatus.active => context.colors.primary,
        OrderStatus.delivered => const Color(0xFF1E9E63),
        _ => context.colors.onSurfaceVariant,
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: () => context.push<void>(OrderDetailPage(orderId: order.id)),
    child: Row(
      spacing: Gap.md,
      children: [
        ProductThumb(productId: order.lines.first.productId),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(
                order.lines.map((l) => l.name).join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                '${Fmt.date(order.placedAt)}, ${Fmt.money(order.total)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              OrderPill(order),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
