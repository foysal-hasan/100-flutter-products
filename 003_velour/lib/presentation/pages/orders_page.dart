import 'package:velour/core/core.dart';

import '../../domain/order.dart';
import '../widgets/product_thumb.dart';
import 'order_detail_page.dart';

/// Status of [order] in a few words.
String orderStatus(Order order, DateTime now) {
  if (order.isCancelled) return 'Cancelled';
  if (!order.isDeliveredAt(now)) {
    return '${order.stageAt(now).label}, arrives '
        '${Fmt.weekday(order.deliveredAt)}';
  }
  if (order.kind == OrderKind.trial) {
    return order.trialPhaseAt(now) == TrialPhase.deciding
        ? 'Decide by ${Fmt.weekday(order.decideBefore)}'
        : 'Kept ${order.kept.length} of ${order.lines.length}';
  }
  return order.returnedAt == null
      ? 'Delivered ${Fmt.date(order.deliveredAt)}'
      : 'Returned ${order.returnedLineIds.length} of ${order.lines.length}';
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrderKind? _kind;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders and trials')),
    body: CollectionView<Order>(
      empty: const EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No orders yet',
        message: 'Purchases and trial boxes are kept here.',
      ),
      builder: (context, orders) {
        final shown =
            orders.where((o) => _kind == null || o.kind == _kind).toList()
              ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            ChoiceChips<OrderKind?>(
              values: const [null, ...OrderKind.values],
              selected: _kind,
              labelOf: (kind) => kind?.label ?? 'All',
              onSelected: (kind) => setState(() => _kind = kind),
            ),
            const SizedBox(height: Gap.sm),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'None of this kind',
                actionLabel: 'Show all',
                onAction: () => setState(() => _kind = null),
              ),
            for (final order in shown) _OrderRow(order),
          ],
        );
      },
    ),
  );
}

class _OrderRow extends StatelessWidget {
  const _OrderRow(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final needsDecision =
        order.kind == OrderKind.trial &&
        order.trialPhaseAt(now) == TrialPhase.deciding &&
        !order.isCancelled;
    return InkWell(
      onTap: () => context.push<void>(OrderDetailPage(orderId: order.id)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.colors.outlineVariant),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            spacing: 14,
            children: [
              ProductThumb(
                garmentId: order.lines.first.garmentId,
                colour: order.lines.first.colour,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.lines.map((l) => l.name).join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.kind.label}, ${Fmt.date(order.placedAt)}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      orderStatus(order, now),
                      style: context.text.bodyMedium?.copyWith(
                        color: needsDecision ? context.colors.tertiary : null,
                        fontWeight: needsDecision ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
