import 'package:solemate/core/core.dart';

import '../../domain/order.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';
import '../order_desk.dart';
import '../widgets/order_timeline.dart';
import '../widgets/product_thumb.dart';
import '../widgets/summary_rows.dart';
import 'cart_page.dart';
import 'drop_page.dart';
import 'orders_page.dart';
import 'return_page.dart';
import 'reviews_page.dart';
import 'sneaker_page.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  Future<void> _cancel(BuildContext context, Order order) async {
    final desk = OrderDesk.of(context);
    final isSure = await context.confirm(
      title: 'Cancel this order?',
      message:
          '${Fmt.money(order.total)} is refunded and your sizes go back '
          'on sale.',
      action: 'Cancel order',
    );
    if (!isSure) return;
    final isDone = await desk.cancel(order);
    if (context.mounted) {
      context.toast(
        isDone ? 'Order cancelled' : 'Too late, the order is already packed',
      );
    }
  }

  Future<void> _reorder(BuildContext context, Order order) async {
    final added = await OrderDesk.of(context).reorder(order);
    if (!context.mounted) return;
    if (added == 0) {
      context.toast('These sizes are sold out');
    } else {
      await context.push<void>(const CartPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
        ),
      );
    }
    final now = DateTime.now();
    final status = order.statusAt(now);
    final returned = order.returned;
    return Scaffold(
      appBar: AppBar(
        title: Text(order.id),
        actions: [
          Center(child: OrderPill(order)),
          const SizedBox(width: 20),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (returned != null)
            _Banner(
              icon: Icons.assignment_return_outlined,
              text:
                  'Return booked ${Fmt.date(returned.requestedAt)}, '
                  '${returned.reason.label.toLowerCase()}. '
                  '${Fmt.money(returned.refund)} refunded.',
            )
          else if (status == OrderStatus.cancelled)
            _Banner(
              icon: Icons.cancel_outlined,
              text:
                  'Cancelled ${Fmt.date(order.cancelledAt!)}. '
                  '${Fmt.money(order.total)} refunded.',
            )
          else
            OrderTimeline(order),
          const SectionHeader('Items'),
          for (final line in order.lines)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ProductThumb(productId: line.productId, size: 56),
              title: Text(line.name, style: context.text.titleSmall),
              subtitle: Text(
                '${context.sizes.format(line.size)}, quantity ${line.quantity}',
              ),
              trailing: Text(
                Fmt.money(line.total),
                style: context.text.titleSmall,
              ),
              onTap: () => context.push<void>(
                line.dropId != null
                    ? DropPage(dropId: line.dropId!)
                    : status == OrderStatus.delivered
                    ? ReviewsPage(shoeId: line.productId)
                    : SneakerPage(shoeId: line.productId),
              ),
            ),
          if (status == OrderStatus.delivered)
            Text(
              'Tap a pair to review it.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          const SectionHeader('Delivery'),
          Text(order.recipient, style: context.text.titleSmall),
          Text(order.address, style: context.text.bodyMedium),
          Text(
            '${order.method.label}, ${order.method.estimate}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          SummaryRows(
            subtotal: order.subtotal,
            discount: order.discount,
            shipping: order.shipping,
            total: order.total,
            totalLabel: 'Total paid',
          ),
          const SizedBox(height: Gap.xl),
          if (order.canCancel(now))
            OutlinedButton(
              onPressed: () => _cancel(context, order),
              child: const Text('Cancel order'),
            ),
          if (order.canReturn(now)) ...[
            OutlinedButton(
              onPressed: () => context.push<void>(ReturnPage(order: order)),
              child: const Text('Return items'),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              'Free returns until ${Fmt.date(order.returnBefore)}',
              textAlign: TextAlign.center,
              style: context.text.bodySmall,
            ),
          ],
          if (status != OrderStatus.active &&
              order.lines.any(
                (l) =>
                    context
                        .watch<CollectionCubit<Sneaker>>()
                        .byId(l.productId)
                        ?.isDropOnly ==
                    false,
              )) ...[
            const SizedBox(height: Gap.sm),
            FilledButton(
              onPressed: () => _reorder(context, order),
              child: const Text('Buy again'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(icon, color: context.colors.primary),
        Expanded(child: Text(text, style: context.text.bodyMedium)),
      ],
    ),
  );
}
