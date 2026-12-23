import 'package:simmer/core/core.dart' show Entity;

import 'measure.dart';
import 'recipe.dart';

class ShoppingItem extends Entity {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.unit,
    required this.aisle,
    this.checked = false,
    this.recipes = const [],
  });

  @override
  final String id;
  final String name;

  /// Zero when no quantity matters.
  final double amount;
  final String unit;
  final Aisle aisle;
  final bool checked;

  /// Titles of the recipes that need it.
  final List<String> recipes;

  ShoppingItem copyWith({
    double? amount,
    bool? checked,
    List<String>? recipes,
  }) => ShoppingItem(
    id: id,
    name: name,
    amount: amount ?? this.amount,
    unit: unit,
    aisle: aisle,
    checked: checked ?? this.checked,
    recipes: recipes ?? this.recipes,
  );

  @override
  List<Object?> get props => [id, name, amount, unit, aisle, checked, recipes];
}

/// What has to change on the list after adding ingredients.
class ShoppingChanges {
  const ShoppingChanges({required this.added, required this.updated});

  final List<ShoppingItem> added;
  final List<ShoppingItem> updated;

  int get count => added.length + updated.length;
}

/// Adds recipes at the requested servings to [list]. Equal ingredients merge
/// when their units allow it, bought items are left alone, and [staples] are
/// skipped.
ShoppingChanges addToShopping({
  required List<ShoppingItem> list,
  required Iterable<(Recipe, int servings)> recipes,
  required String Function() newId,
  Set<String> staples = const {},
}) {
  final skip = staples.map((s) => s.toLowerCase()).toSet();
  final added = <ShoppingItem>[];
  final updated = <String, ShoppingItem>{};

  for (final (recipe, servings) in recipes) {
    for (final i in recipe.ingredients) {
      if (skip.contains(i.name.toLowerCase())) continue;
      final amount = i.amountFor(servings, recipe.servings);
      ShoppingItem? merge(ShoppingItem item) {
        if (item.checked || item.name.toLowerCase() != i.name.toLowerCase()) {
          return null;
        }
        final sum = amount == 0
            ? item.amount
            : addQuantities(item.amount, item.unit, amount, i.unit);
        return sum == null
            ? null
            : item.copyWith(
                amount: sum,
                recipes: {...item.recipes, recipe.title}.toList(),
              );
      }

      var merged = false;
      for (final (index, item) in added.indexed) {
        final next = merge(item);
        if (next == null) continue;
        added[index] = next;
        merged = true;
        break;
      }
      if (merged) continue;
      for (final item in list) {
        final next = merge(updated[item.id] ?? item);
        if (next == null) continue;
        updated[item.id] = next;
        merged = true;
        break;
      }
      if (merged) continue;
      added.add(
        ShoppingItem(
          id: newId(),
          name: i.name,
          amount: amount,
          unit: i.unit,
          aisle: i.aisle,
          recipes: [recipe.title],
        ),
      );
    }
  }
  return ShoppingChanges(added: added, updated: updated.values.toList());
}
