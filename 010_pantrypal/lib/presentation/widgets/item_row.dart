import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_item.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../pages/item_page.dart';
import 'product_art.dart';

/// List row with a one-tap "use" button.
class ItemRow extends StatelessWidget {
  const ItemRow(this.item, {super.key});

  final PantryItem item;

  @override
  Widget build(BuildContext context) {
    final soon = context.select((PreferencesCubit c) => c.state.soonDays);
    final freshness = item.freshness(Clock.now(), soon);
    final next = item.nextExpiry;
    final expired = freshness == Freshness.expired;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push<void>(ItemPage(id: item.id)),
        child: Row(
          spacing: Gap.md,
          children: [
            ProductTile(
              item.art,
              size: 58,
              color: freshnessColor(freshness),
              faded: item.quantity == 0,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    next == null ? 'Out of stock' : expiryLabel(next),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: freshness == Freshness.fresh
                          ? context.colors.onSurfaceVariant
                          : freshnessColor(freshness),
                      fontWeight: freshness == Freshness.fresh
                          ? null
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amountLabel(item.quantity, item.unit),
              style: context.text.titleSmall,
            ),
            IconButton.filledTonal(
              tooltip: expired ? 'Check ${item.name}' : 'Use one ${item.name}',
              visualDensity: VisualDensity.compact,
              onPressed: item.quantity == 0
                  ? null
                  : expired
                  ? () => context.push<void>(ItemPage(id: item.id))
                  : () => context.useItem(item, 1),
              icon: Icon(
                expired ? Icons.arrow_forward_rounded : Icons.remove_rounded,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
