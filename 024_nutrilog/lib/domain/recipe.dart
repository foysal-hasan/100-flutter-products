import 'package:nutrilog/core/core.dart';

import 'nutrition.dart';

/// A weighed ingredient. Keeps its own nutrition, so that deleting a food never
/// breaks a recipe.
class Ingredient extends Equatable {
  const Ingredient({
    required this.foodId,
    required this.name,
    required this.grams,
    required this.per100g,
  });

  Ingredient.of(Food food, int grams)
    : this(
        foodId: food.id,
        name: food.name,
        grams: grams,
        per100g: food.per100g,
      );

  final String foodId;
  final String name;
  final int grams;
  final Macros per100g;

  Macros get macros => per100g * (grams / 100);

  Ingredient withGrams(int value) =>
      Ingredient(foodId: foodId, name: name, grams: value, per100g: per100g);

  @override
  List<Object?> get props => [foodId, name, grams, per100g];
}

class Recipe extends Entity {
  const Recipe({
    required this.id,
    required this.name,
    required this.servings,
    required this.minutes,
    required this.ingredients,
    this.steps = const [],
    this.color = 0xFF65A30D,
  });

  @override
  final String id;
  final String name;
  final int servings;
  final int minutes;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final int color;

  int get totalGrams => ingredients.fold(0, (s, i) => s + i.grams);
  int get servingGrams => (totalGrams / servings).round();

  Macros get perServing =>
      ingredients.fold(const Macros(), (s, i) => s + i.macros) * (1 / servings);

  FoodEntry log({
    required String id,
    required DateTime date,
    required Meal meal,
    double portions = 1,
  }) => FoodEntry(
    id: id,
    name: name,
    meal: meal,
    date: date,
    grams: (totalGrams / servings * portions).round(),
    macros: perServing * portions,
    recipeId: this.id,
  );

  static String? problem(String name, List<Ingredient> ingredients) {
    if (name.trim().isEmpty) return 'Give the recipe a name';
    if (ingredients.isEmpty) return 'Add at least one ingredient';
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    servings,
    minutes,
    ingredients,
    steps,
    color,
  ];
}

/// A meal saved from the diary, logged again in one tap.
class SavedMeal extends Entity {
  const SavedMeal({required this.id, required this.name, required this.items});

  @override
  final String id;
  final String name;

  /// Entries used as a template; their dates and ids are ignored.
  final List<FoodEntry> items;

  Macros get macros => totalMacros(items);

  @override
  List<Object?> get props => [id, name, items];
}
