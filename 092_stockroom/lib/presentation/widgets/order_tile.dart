import 'package:stockroom/core/core.dart';

import '../../domain/purchase_order.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/order_page.dart';
import 'category_style.dart';
import 'tone_pill.dart';

class OrderTile extends StatelessWidget {
  const OrderTile(this.order, {super.key});

  final PurchaseOrder order;

  @override
  Widget build(BuildContext context) {
    final supplier = context.watch<CollectionCubit<Supplier>>().byId(
      order.supplierId,
    );
    final late = order.isLate(DateTime.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => context.push<void>(OrderPage(orderId: order.id)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                Text(order.number, style: context.text.titleSmall),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TonePill(
                      late ? 'Late' : order.status.label,
                      color: late ? context.colors.error : order.status.color,
                    ),
                  ),
                ),
                Text(
                  context.money(order.total),
                  style: context.text.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    supplier?.name ?? 'Removed supplier',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ),
                Text(
                  order.isOpen
                      ? 'Due ${Fmt.dayMonth(order.expected)}'
                      : Fmt.dayMonth(order.createdAt),
                  style: muted?.copyWith(
                    color: late ? context.colors.error : null,
                  ),
                ),
              ],
            ),
            if (order.isOpen) ...[
              const SizedBox(height: 10),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: order.progress,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                      color: order.status.color,
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                  Text(
                    '${order.receivedUnits} of ${order.orderedUnits}',
                    style: muted,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
