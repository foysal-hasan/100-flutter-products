import 'package:gadgetry/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/gadget.dart';
import '../../domain/order.dart';
import '../service_desk.dart';
import '../widgets/bill.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'gadget_page.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  Future<void> _cancel(BuildContext context, Order order) async {
    final desk = ServiceDesk.of(context);
    final isSure = await context.confirm(
      title: 'Cancel this order?',
      message: 'You are not charged and a used trade-in offer comes back.',
      action: 'Cancel order',
    );
    if (!isSure) return;
    final isDone = await desk.cancel(order);
    if (context.mounted) {
      context.toast(isDone ? 'Order cancelled' : 'It is already packed');
    }
  }

  Future<void> _return(BuildContext context, Order order, CartLine line) async {
    final desk = ServiceDesk.of(context);
    final isSure = await context.confirm(
      title: 'Return ${line.name}?',
      message:
          'Erase it first. We refund ${Fmt.money(order.refundFor(line))} once '
          'it arrives.',
      action: 'Return it',
    );
    if (!isSure) return;
    final isDone = await desk.returnLine(order, line);
    if (context.mounted) {
      context.toast(isDone ? 'Return booked' : 'The return period has ended');
    }
  }

  Future<void> _match(BuildContext context, Order order) async {
    final refund = await ServiceDesk.of(context).matchPrices(order);
    if (context.mounted && refund > 0) {
      context.toast('${Fmt.money(refund)} is on its way back to you');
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
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final match = order.lines.fold<double>(
      0,
      (sum, line) =>
          sum +
          (order.priceMatchFor(line, gadgets.byId(line.gadgetId), now) ?? 0),
    );
    final stage = order.stageAt(now);
    return Scaffold(
      appBar: AppBar(title: Text(order.id)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (match > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: _MatchCard(match, onClaim: () => _match(context, order)),
            ),
          if (order.isCancelled)
            AppCard(
              child: Text(
                'Cancelled ${Fmt.date(order.cancelledAt!)}. Nothing was '
                'charged.',
              ),
            )
          else
            StageList(
              steps: [
                for (final step in OrderStage.values)
                  (
                    label: step.label,
                    at: order.reachedAt(step),
                    isDone: step.index <= stage.index,
                  ),
              ],
            ),
          const SectionHeader('Items'),
          for (final line in order.lines)
            _LineRow(
              order,
              line,
              onReturn: order.canReturn(line, now)
                  ? () => _return(context, order, line)
                  : null,
            ),
          const SectionHeader('Delivery'),
          Text(order.recipient, style: context.text.titleSmall),
          Text(order.address, style: context.text.bodyMedium),
          const SizedBox(height: Gap.xl),
          Bill(
            subtotal: order.subtotal,
            discount: order.discount,
            shipping: order.shipping,
            credit: order.credit,
            total: order.total,
          ),
          if (order.months > 1 && !order.isCancelled) _Payments(order),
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

class _MatchCard extends StatelessWidget {
  const _MatchCard(this.amount, {required this.onClaim});

  final double amount;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      spacing: Gap.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${Fmt.money(amount)} back',
                style: context.text.titleLarge?.copyWith(
                  color: goodColor(context),
                ),
              ),
              Text(
                'The price dropped after you bought it.',
                style: context.text.bodyMedium,
              ),
            ],
          ),
        ),
        FilledButton(onPressed: onClaim, child: const Text('Claim')),
      ],
    ),
  );
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.order, this.line, {required this.onReturn});

  final Order order;
  final CartLine line;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    final matched = order.priceMatches[line.id];
    final notes = [
      if (line.variant.isNotEmpty) line.variant,
      if (line.quantity > 1) 'quantity ${line.quantity}',
      if (line.hasShield) 'Shield plan',
      if (matched != null) '${Fmt.money(matched)} price match',
      if (order.returnedLineIds.contains(line.id)) 'Returned',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        spacing: Gap.md,
        children: [
          InkWell(
            onTap: () =>
                context.push<void>(GadgetPage(gadgetId: line.gadgetId)),
            child: ProductThumb(gadgetId: line.gadgetId),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: context.text.titleSmall),
                if (notes.isNotEmpty)
                  Text(
                    notes.join(', '),
                    style: context.text.bodySmall?.copyWith(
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
}

class _Payments extends StatelessWidget {
  const _Payments(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final schedule = instalments(order.total, order.months, order.placedAt);
    final paid = schedule.where((p) => !p.dueOn.isAfter(now)).length;
    final next = schedule.elementAtOrNull(paid);
    final left = schedule
        .skip(paid)
        .fold<double>(0, (sum, payment) => sum + payment.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Monthly payments'),
        Row(
          spacing: 4,
          children: [
            for (var i = 0; i < order.months; i++)
              Expanded(
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: i < paid
                        ? context.colors.primary
                        : context.colors.outlineVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.md),
        InfoRow('Paid', '$paid of ${order.months}'),
        if (next != null) ...[
          InfoRow(
            'Next',
            '${Fmt.money(next.amount)} on ${Fmt.date(next.dueOn)}',
          ),
          InfoRow('Left to pay', Fmt.money(toCents(left))),
        ],
      ],
    );
  }
}
