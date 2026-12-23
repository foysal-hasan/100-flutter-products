import 'package:simmer/core/core.dart';

import '../domain/meal_plan.dart';
import '../domain/recipe.dart';
import '../domain/shopping.dart';
import 'cubits/preferences_cubit.dart';
import 'formatting.dart';
import 'widgets/plan_sheet.dart';

/// User actions shared by several screens.
extension SimmerActions on BuildContext {
  void toggleFavourite(Recipe r) => read<CollectionCubit<Recipe>>().update(
    r.copyWith(favourite: !r.favourite),
  );

  /// Removes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String label) {
    final collection = read<CollectionCubit<T>>()..remove(item.id);
    _undoBar('$label removed', () => collection.add(item));
  }

  void _undoBar(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  /// Puts the ingredients of [recipes] on the shopping list.
  Future<void> shopFor(List<(Recipe, int)> recipes) async {
    final cubit = read<CollectionCubit<ShoppingItem>>();
    final changes = addToShopping(
      list: cubit.items,
      recipes: recipes,
      staples: read<PreferencesCubit>().state.staples,
      newId: newId,
    );
    toast(
      changes.count == 0
          ? 'You already have everything'
          : '${countLabel(changes.count, 'item')} on your shopping list',
    );
    for (final item in changes.updated) {
      await cubit.update(item);
    }
    for (final item in changes.added) {
      await cubit.add(item);
    }
  }

  /// Asks for a day, meal and servings, then plans [recipe].
  Future<void> planRecipe(Recipe recipe, {int? servings}) async {
    final cubit = read<CollectionCubit<PlannedMeal>>();
    final meal = await sheet<PlannedMeal>(
      (_) => PlanSheet(recipe: recipe, servings: servings),
    );
    if (meal == null || !mounted) return;
    toast('${recipe.title} planned for ${dayInText(meal.date)}');
    await cubit.add(meal);
  }
}
