import 'package:pantrypal/core/core.dart';

import '../../domain/pantry_event.dart';
import '../formatting.dart';

class EventRow extends StatelessWidget {
  const EventRow({
    super.key,
    required this.event,
    this.named = true,
    this.showDay = true,
    this.onTap,
  });

  final PantryEvent event;

  /// Shows the product name, for lists that mix products.
  final bool named;
  final bool showDay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (event.kind) {
      EventKind.bought => (
        Icons.add_shopping_cart_rounded,
        const Color(0xFF3B78B8),
      ),
      EventKind.used => (Icons.restaurant_rounded, const Color(0xFF3E9B6E)),
      EventKind.wasted => (
        Icons.delete_outline_rounded,
        const Color(0xFFD64545),
      ),
      EventKind.opened => (Icons.lock_open_rounded, const Color(0xFFD98A1F)),
      EventKind.corrected => (
        Icons.fact_check_outlined,
        context.colors.onSurfaceVariant,
      ),
    };
    final amount = amountLabel(event.quantity, event.unit);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          spacing: Gap.md,
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: tone.withValues(alpha: 0.13),
              child: Icon(icon, size: 19, color: tone),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    named ? event.itemName : '${event.kind.label} $amount',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    [
                      if (named) '${event.kind.label} $amount',
                      event.by,
                      if (showDay) dayLabel(event.at),
                      if (event.reason.isNotEmpty) event.reason,
                    ].join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (event.value > 0)
              Text(
                context.money(event.value),
                style: context.text.labelLarge?.copyWith(
                  color: event.kind == EventKind.wasted ? tone : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
