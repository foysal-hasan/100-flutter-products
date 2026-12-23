import 'pantry_item.dart';

/// Difference between recorded and counted stock of one item.
class StockCorrection {
  const StockCorrection(this.item, this.counted);

  final PantryItem item;
  final int counted;

  int get difference => counted - item.quantity;

  /// Missing units count as used, oldest first. Extra units become a batch
  /// with the usual shelf life.
  PantryItem apply(DateTime now, String Function() newId) => difference <= 0
      ? item.use(-difference)
      : item.add(
          Batch(
            id: newId(),
            quantity: difference,
            addedOn: DateTime(now.year, now.month, now.day),
            expiresOn: DateTime(now.year, now.month, now.day + item.shelfDays),
          ),
        );
}

/// Items whose count differs from the record.
List<StockCorrection> corrections(
  Iterable<PantryItem> items,
  Map<String, int> counts,
) => [
  for (final i in items)
    if (counts[i.id] case final counted? when counted != i.quantity)
      StockCorrection(i, counted),
];
