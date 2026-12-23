import 'package:nestling/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/order.dart';
import '../home_desk.dart';
import '../widgets/home_widgets.dart';
import '../widgets/room_scene.dart';
import 'furniture_page.dart';
import 'orders_page.dart';
import 'reschedule_page.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  Future<void> _cancel(BuildContext context, Order order) async {
    final desk = HomeDesk.of(context);
    final isSure = await context.confirm(
      title: 'Cancel this order?',
      message: 'You pay nothing. Pieces made for you go to someone else.',
      action: 'Cancel order',
    );
    if (!isSure) return;
    final isDone = await desk.cancel(order);
    if (context.mounted) {
      context.toast(isDone ? 'Order cancelled' : 'The van is already planned');
    }
  }

  Future<void> _return(BuildContext context, Order order, CartLine line) async {
    final desk = HomeDesk.of(context);
    final isSure = await context.confirm(
      title: 'Return ${line.name}?',
      message:
          'We collect it within a week, built or not, and refund '
          '${Fmt.money(order.refundFor(line))}.',
      action: 'Return it',
    );
    if (!isSure) return;
    final isDone = await desk.returnLine(order, line);
    if (context.mounted) {
      context.toast(isDone ? 'Return booked' : 'The 60 days have passed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.local_shipping_outlined,
          title: 'Order not found',
        ),
      );
    }
    final now = DateTime.now();
    final canChange = order.canChange(now);
    return Scaffold(
      appBar: AppBar(title: Text(order.id)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(orderStatus(order, now), style: context.text.headlineSmall),
          Text(
            order.level.label,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (!order.isCancelled) _Steps(order),
          if (canChange) ...[
            const SizedBox(height: Gap.lg),
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _cancel(context, order),
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        context.push<void>(ReschedulePage(order: order)),
                    child: const Text('Change date'),
                  ),
                ),
              ],
            ),
          ],
          const SectionHeader('Pieces'),
          for (final line in order.lines)
            _LineRow(
              order,
              line,
              onReturn: order.canReturn(line, now)
                  ? () => _return(context, order, line)
                  : null,
            ),
          const SectionHeader('Delivered to'),
          Text(order.recipient, style: context.text.titleSmall),
          Text(order.address, style: context.text.bodyLarge),
          const SizedBox(height: Gap.xl),
          Bill(
            subtotal: order.subtotal,
            discount: order.discount,
            shipping: order.shipping,
            service: order.service,
            total: order.total,
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final current = order.stageAt(DateTime.now());
    return AppCard(
      child: Column(
        spacing: Gap.md,
        children: [
          for (final stage in OrderStage.values)
            Row(
              spacing: Gap.md,
              children: [
                Icon(
                  stage.index <= current.index
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 20,
                  color: stage.index <= current.index
                      ? context.colors.tertiary
                      : context.colors.outline,
                ),
                Expanded(
                  child: Text(
                    stage.label,
                    style: stage == current
                        ? context.text.titleSmall
                        : context.text.bodyMedium,
                  ),
                ),
                Text(
                  Fmt.weekday(order.reachedAt(stage)),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.order, this.line, {required this.onReturn});

  final Order order;
  final CartLine line;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      spacing: Gap.md,
      children: [
        InkWell(
          onTap: () => context.push<void>(
            FurniturePage(furnitureId: line.furnitureId, finish: line.finish),
          ),
          child: ProductThumb(
            furnitureId: line.furnitureId,
            finish: line.finish,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.name, style: context.text.titleSmall),
              Text(
                order.returnedLineIds.contains(line.id)
                    ? 'Returned, ${Fmt.money(order.refundFor(line))} refunded'
                    : line.quantity > 1
                    ? '${line.finish}, quantity ${line.quantity}'
                    : line.finish,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(Fmt.money(line.total), style: context.text.bodyMedium),
            ],
          ),
        ),
        if (onReturn != null)
          TextButton(onPressed: onReturn, child: const Text('Return')),
      ],
    ),
  );
}
