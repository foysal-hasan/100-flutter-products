import 'package:nutrilog/core/core.dart';

import 'nutrition.dart';
import 'recipe.dart';

/// Something the user added by hand or ticked off. A ticked plan item remembers
/// the amount bought, so that planning more brings it back.
class ShoppingMark extends Entity {
  const ShoppingMark({
    required this.id,
    required this.name,
    this.grams = 0,
    this.done = false,
    this.manual = false,
  });

  @override
  final String id;
  final String name;
  final int grams;
  final bool done;
  final bool manual;

  @override
  List<Object?> get props => [id, name, grams, done, manual];
}

class ShoppingItem extends Equatable {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.done,
    this.grams = 0,
    this.category = 'Other',
    this.manual = false,
  });

  final String id;
  final String name;
  final int grams;
  final String category;
  final bool done;
  final bool manual;

  @override
  List<Object?> get props => [id, name, grams, category, done, manual];
}

String shoppingId(String name) =>
    'need-${name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-')}';

/// What to buy for the [days] after [today]. Recipes are split into their
/// ingredients and equal foods are added up.
List<ShoppingItem> shoppingList({
  required List<FoodEntry> entries,
  required List<Recipe> recipes,
  required List<Food> foods,
  required List<ShoppingMark> marks,
  required DateTime today,
  int days = 7,
}) {
  final needs = <String, int>{};
  void add(String name, num grams) =>
      needs[name] = (needs[name] ?? 0) + grams.round();
  final last = addDays(today, days);
  for (final entry in entries) {
    final day = entry.date.dateOnly;
    if (!day.isAfter(today.dateOnly) || day.isAfter(last)) continue;
    final recipe = recipes.where((r) => r.id == entry.recipeId).firstOrNull;
    if (recipe == null || recipe.totalGrams == 0) {
      if (entry.grams > 0) add(entry.name, entry.grams);
      continue;
    }
    for (final i in recipe.ingredients) {
      add(i.name, i.grams * entry.grams / recipe.totalGrams);
    }
  }
  final byId = {for (final m in marks) m.id: m};
  final categories = {for (final f in foods) f.name: f.category};
  final items = [
    for (final MapEntry(key: name, value: grams) in needs.entries)
      () {
        final mark = byId[shoppingId(name)];
        final bought = mark?.done ?? false ? mark!.grams : 0;
        return ShoppingItem(
          id: shoppingId(name),
          name: name,
          grams: bought >= grams ? grams : grams - bought,
          category: categories[name] ?? 'Other',
          done: bought >= grams,
        );
      }(),
    for (final m in marks)
      if (m.manual)
        ShoppingItem(id: m.id, name: m.name, done: m.done, manual: true),
  ];
  return items..sort((a, b) {
    final order = a.category.compareTo(b.category);
    return order == 0 ? a.name.compareTo(b.name) : order;
  });
}
