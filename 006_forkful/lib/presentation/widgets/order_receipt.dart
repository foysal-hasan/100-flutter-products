import 'package:forkful/core/core.dart';

import '../../domain/food_order.dart';
import '../formatting.dart';
import 'price_breakdown.dart';

class OrderReceipt extends StatelessWidget {
  const OrderReceipt({super.key, required this.order});

  final FoodOrder order;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Receipt', style: context.text.titleMedium),
          const SizedBox(height: Gap.md),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text(
                    '${item.quantity}x',
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: context.text.bodyMedium),
                        if (item.optionNames.isNotEmpty)
                          Text(item.optionNames.join(', '), style: muted),
                        if (item.note.isNotEmpty)
                          Text('"${item.note}"', style: muted),
                      ],
                    ),
                  ),
                  Text(usd(item.total), style: context.text.labelLarge),
                ],
              ),
            ),
          const Divider(height: Gap.xl),
          PriceBreakdown(
            subtotal: order.subtotal,
            delivery: order.delivery,
            service: order.service,
            discount: order.discount,
            tip: order.tip,
            total: order.total,
            pickup: order.pickup,
            refunded: order.cancelledAt == null ? order.refunded : order.total,
          ),
          const Divider(height: Gap.xl),
          for (final (icon, text) in [
            (Icons.credit_card_rounded, order.payment),
            (Icons.place_outlined, order.address),
            if (order.instructions.isNotEmpty)
              (Icons.sticky_note_2_outlined, order.instructions),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                spacing: 10,
                children: [
                  Icon(icon, size: 18, color: context.colors.onSurfaceVariant),
                  Expanded(child: Text(text, style: muted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
