import 'package:velour/core/core.dart';

import '../../domain/bag.dart';
import '../../domain/order.dart';
import '../house_desk.dart';
import '../widgets/house_widgets.dart';
import '../widgets/product_thumb.dart';
import '../widgets/summary_rows.dart';
import 'garment_page.dart';
import 'orders_page.dart';
import 'send_back_page.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  Future<void> _cancel(BuildContext context, Order order) async {
    final desk = HouseDesk.of(context);
    final isSure = await context.confirm(
      title: 'Cancel this order?',
      message: 'You pay nothing and the pieces go back on the rail.',
      action: 'Cancel order',
    );
    if (!isSure) return;
    final isDone = await desk.cancel(order);
    if (context.mounted) {
      context.toast(
        isDone ? 'Order cancelled' : 'It is already being prepared',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<Order>>().byId(orderId);
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Order not found',
        ),
      );
    }
    final now = DateTime.now();
    final isTrial = order.kind == OrderKind.trial;
    final isDeciding =
        isTrial &&
        !order.isCancelled &&
        order.trialPhaseAt(now) == TrialPhase.deciding;
    final canReturn = order.returnable(now).isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(order.id)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(order.kind.label, style: context.text.headlineMedium),
          Text(
            orderStatus(order, now),
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          if (!order.isCancelled) _Journey(order),
          const ChapterTitle('Pieces'),
          for (final line in order.lines)
            _LineRow(
              line,
              note: order.returnedLineIds.contains(line.id)
                  ? 'Sent back'
                  : isTrial &&
                        order.trialPhaseAt(now) == TrialPhase.settled &&
                        !order.isCancelled
                  ? 'Kept'
                  : line.isTailored
                  ? 'Tailored to you'
                  : null,
            ),
          const ChapterTitle('Delivered to'),
          Text(order.recipient, style: context.text.titleSmall),
          Text(order.address, style: context.text.bodyLarge),
          const SizedBox(height: Gap.xl),
          if (isTrial)
            Row(
              children: [
                Expanded(
                  child: Text(
                    isDeciding ? 'Charged so far' : 'Charged',
                    style: context.text.titleLarge,
                  ),
                ),
                Text(
                  Fmt.money(order.chargedAt(now)),
                  style: context.text.titleLarge,
                ),
              ],
            )
          else
            SummaryRows(
              subtotal: order.subtotal,
              discount: order.discount,
              shipping: order.shipping,
              total: order.total,
            ),
          const SizedBox(height: Gap.xl),
          if (order.canCancel(now))
            OutlinedButton(
              onPressed: () => _cancel(context, order),
              child: const Text('Cancel order'),
            ),
          if (canReturn) ...[
            OutlinedButton(
              onPressed: () => context.push<void>(SendBackPage(order: order)),
              child: const Text('Return pieces'),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              'Until ${Fmt.date(order.returnBefore)}. Tailored pieces stay '
              'with you.',
              style: context.text.bodyMedium,
            ),
          ],
        ],
      ),
      bottomNavigationBar: isDeciding
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: () => context.push<void>(SendBackPage(order: order)),
                child: const Text('Decide what stays'),
              ),
            )
          : null,
    );
  }
}

class _Journey extends StatelessWidget {
  const _Journey(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final current = order.stageAt(DateTime.now());
    return Column(
      children: [
        for (final stage in OrderStage.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              spacing: 14,
              children: [
                Icon(
                  stage.index <= current.index
                      ? Icons.circle
                      : Icons.circle_outlined,
                  size: 11,
                  color: stage.index <= current.index
                      ? context.colors.tertiary
                      : context.colors.onSurfaceVariant,
                ),
                Expanded(
                  child: Text(
                    stage.label,
                    style: context.text.bodyLarge?.copyWith(
                      fontWeight: stage == current ? FontWeight.w700 : null,
                    ),
                  ),
                ),
                Text(
                  Fmt.weekday(order.placedAt.add(stage.after)),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.line, {this.note});

  final BagLine line;
  final String? note;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(
      GarmentPage(garmentId: line.garmentId, colour: line.colour),
    ),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        spacing: 14,
        children: [
          ProductThumb(garmentId: line.garmentId, colour: line.colour),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: context.text.titleSmall),
                Text(
                  line.variant,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (note != null) Text(note!, style: context.text.labelMedium),
              ],
            ),
          ),
          Text(Fmt.money(line.total), style: context.text.titleSmall),
        ],
      ),
    ),
  );
}
