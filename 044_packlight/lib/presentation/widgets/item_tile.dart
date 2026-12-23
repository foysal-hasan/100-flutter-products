import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';
import '../pages/item_page.dart';

/// Tap to tick, long details behind the arrow, swipe to remove.
class ItemTile extends StatelessWidget {
  const ItemTile({super.key, required this.trip, required this.item});

  final Trip trip;
  final PackItem item;

  @override
  Widget build(BuildContext context) {
    final bag = trip.bag(item.luggageId);
    final details = [
      if (item.isWorn) 'Worn' else context.unit.small(item.totalGrams),
      if (!item.isWorn && bag != null) bag.name,
      if (item.isLastMinute) 'last minute',
      if (item.isLiquid) '${item.millilitres} ml',
    ];
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => context.removeItem(trip.id, item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: context.colors.error.withValues(alpha: 0.12),
        child: Icon(Icons.delete_outline_rounded, color: context.colors.error),
      ),
      child: InkWell(
        onTap: () => context.updateTrip(trip.id, (t) => t.toggle(item.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
          child: Row(
            children: [
              Checkbox(
                value: item.isPacked,
                onChanged: (_) =>
                    context.updateTrip(trip.id, (t) => t.toggle(item.id)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: context.text.bodyLarge?.copyWith(
                        color: item.isPacked
                            ? context.colors.onSurfaceVariant
                            : null,
                        decoration: item.isPacked
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      details.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit ${item.name}',
                onPressed: () =>
                    context.push<void>(ItemPage(tripId: trip.id, item: item)),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
