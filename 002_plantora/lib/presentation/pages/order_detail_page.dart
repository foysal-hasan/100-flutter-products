import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/order.dart';
import '../garden_desk.dart';
import '../widgets/product_thumb.dart';
import '../widgets/summary_rows.dart';
import 'claim_page.dart';
import 'garden_plant_form_page.dart';
import 'orders_page.dart';
import 'plant_page.dart';
import 'supply_page.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  Future<void> _cancel(BuildContext context, Order order) async {
    final desk = GardenDesk.of(context);
    final isSure = await context.confirm(
      title: 'Cancel this order?',
      message: 'You pay nothing and the plants stay in the greenhouse.',
      action: 'Cancel order',
    );
    if (!isSure) return;
    final isDone = await desk.cancel(order);
    if (context.mounted) {
      context.toast(isDone ? 'Order cancelled' : 'It is already packed');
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
    return Scaffold(
      appBar: AppBar(title: Text(order.id)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(orderStatus(order, now), style: context.text.titleMedium),
          const SizedBox(height: Gap.lg),
          if (!order.isCancelled) _Progress(order),
          const SectionHeader('In the box'),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LineCard(order, line),
            ),
          const SectionHeader('Delivered to'),
          Text(order.recipient, style: context.text.titleSmall),
          Text(order.address, style: context.text.bodyLarge),
          const SizedBox(height: Gap.xl),
          SummaryRows(
            subtotal: order.subtotal,
            discount: order.discount,
            shipping: order.shipping,
            total: order.total,
          ),
          if (order.canCancel(now)) ...[
            const SizedBox(height: Gap.xl),
            OutlinedButton(
              onPressed: () => _cancel(context, order),
              child: const Text('Cancel order'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.order);

  final Order order;

  static const _icons = [
    Icons.receipt_long_outlined,
    Icons.inventory_2_outlined,
    Icons.local_shipping_outlined,
    Icons.home_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final stage = order.stageAt(DateTime.now());
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final step in OrderStage.values)
            Expanded(
              child: Column(
                spacing: 6,
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: step.index <= stage.index
                        ? context.colors.primary
                        : context.colors.outlineVariant,
                    foregroundColor: step.index <= stage.index
                        ? context.colors.onPrimary
                        : context.colors.onSurfaceVariant,
                    child: Icon(_icons[step.index], size: 19),
                  ),
                  Text(
                    step.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: context.text.labelMedium,
                  ),
                  Text(
                    Fmt.dayMonth(order.reachedAt(step)),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard(this.order, this.line);

  final Order order;
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final claim = order.claimFor(line.id);
    final note = claim != null
        ? 'Claimed: ${claim.problem.label.toLowerCase()}. '
              '${claim.resolution == ClaimResolution.refund ? '${Fmt.money(order.refundFor(line))} refunded' : 'Replacement sent'}.'
        : order.plantedLineIds.contains(line.id)
        ? 'In your garden'
        : null;
    final canPlant = order.canPlant(line, now);
    final canClaim = order.canClaim(line, now);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(
        line.isPlant
            ? PlantPage(plantId: line.productId)
            : SupplyPage(supplyId: line.productId),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: Gap.md,
            children: [
              ProductThumb(productId: line.productId),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name, style: context.text.titleSmall),
                    Text(
                      '${line.variant}, quantity ${line.quantity}',
                      style: context.text.bodySmall,
                    ),
                    if (note != null)
                      Text(
                        note,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              Text(Fmt.money(line.total), style: context.text.titleSmall),
            ],
          ),
          if (canPlant || canClaim)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: Gap.sm,
                children: [
                  if (canClaim)
                    TextButton(
                      onPressed: () => context.push<void>(
                        ClaimPage(order: order, line: line),
                      ),
                      child: const Text('Report a problem'),
                    ),
                  if (canPlant)
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 42),
                      ),
                      onPressed: () => context.push<void>(
                        GardenPlantFormPage(order: order, line: line),
                      ),
                      child: const Text('Add to garden'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
