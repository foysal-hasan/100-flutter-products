import 'package:pantrypal/core/core.dart' show Entity, Equatable;

import 'pantry_item.dart';

/// A stored line of the shopping list. Low items show up without one until the
/// user ticks, changes or skips them.
class ShoppingEntry extends Entity {
  const ShoppingEntry({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.group,
    required this.price,
    this.itemId,
    this.inCart = false,
    this.skipped = false,
  });

  @override
  final String id;
  final String name;
  final int quantity;
  final String unit;
  final FoodGroup group;

  /// Cents per unit, zero when unknown.
  final int price;

  /// The pantry item it restocks, null for one-off items.
  final String? itemId;
  final bool inCart;

  /// Hidden until the next shop although the item is low.
  final bool skipped;

  ShoppingEntry copyWith({int? quantity, bool? inCart, bool? skipped}) =>
      ShoppingEntry(
        id: id,
        name: name,
        quantity: quantity ?? this.quantity,
        unit: unit,
        group: group,
        price: price,
        itemId: itemId,
        inCart: inCart ?? this.inCart,
        skipped: skipped ?? this.skipped,
      );

  @override
  List<Object?> get props => [
    id,
    name,
    quantity,
    unit,
    group,
    price,
    itemId,
    inCart,
    skipped,
  ];
}

class ShoppingLine extends Equatable {
  const ShoppingLine(this.entry, {required this.isStored, required this.isLow});

  final ShoppingEntry entry;

  /// False while it is only suggested by low stock.
  final bool isStored;
  final bool isLow;

  int get cost => entry.quantity * entry.price;

  @override
  List<Object?> get props => [entry, isStored, isLow];
}

/// Merges stored [entries] with suggestions for low items, sorted by aisle and
/// name. A suggestion disappears as soon as an entry for the item exists.
List<ShoppingLine> buildShoppingList(
  Iterable<PantryItem> items,
  Iterable<ShoppingEntry> entries,
) {
  final low = {
    for (final i in items)
      if (i.isLow) i.id,
  };
  final covered = {for (final e in entries) e.itemId};
  return [
    for (final e in entries)
      if (!e.skipped)
        ShoppingLine(e, isStored: true, isLow: low.contains(e.itemId)),
    for (final i in items)
      if (i.isLow && !covered.contains(i.id))
        ShoppingLine(suggestionFor(i), isStored: false, isLow: true),
  ]..sort((a, b) {
    final aisle = a.entry.group.index.compareTo(b.entry.group.index);
    return aisle != 0
        ? aisle
        : a.entry.name.toLowerCase().compareTo(b.entry.name.toLowerCase());
  });
}

ShoppingEntry suggestionFor(PantryItem item, {String? id}) => ShoppingEntry(
  id: id ?? 'low-${item.id}',
  name: item.name,
  quantity: item.restockAmount,
  unit: item.unit,
  group: item.group,
  price: item.price,
  itemId: item.id,
);
