import 'recipe.dart';

/// How well a recipe fits the ingredients at hand.
class KitchenMatch {
  const KitchenMatch({required this.recipe, required this.missing});

  final Recipe recipe;
  final List<Ingredient> missing;

  double get score => recipe.ingredients.isEmpty
      ? 0
      : 1 - missing.length / recipe.ingredients.length;

  bool get isReady => missing.isEmpty;
}

/// Ranks recipes that use at least one thing from [have], best match first.
/// [staples] are assumed to be in the cupboard and never count as missing.
List<KitchenMatch> matchKitchen(
  List<Recipe> recipes,
  Set<String> have,
  Set<String> staples,
) {
  String key(String name) => name.toLowerCase();
  final owned = have.map(key).toSet();
  final always = staples.map(key).toSet();
  return [
    for (final r in recipes)
      if (r.ingredients.any((i) => owned.contains(key(i.name))))
        KitchenMatch(
          recipe: r,
          missing: r.ingredients
              .where(
                (i) =>
                    i.amount > 0 &&
                    !owned.contains(key(i.name)) &&
                    !always.contains(key(i.name)),
              )
              .toList(),
        ),
  ]..sort((a, b) {
    final order = a.missing.length.compareTo(b.missing.length);
    return order != 0 ? order : a.recipe.minutes.compareTo(b.recipe.minutes);
  });
}
