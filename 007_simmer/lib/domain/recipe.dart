import 'package:simmer/core/core.dart' show Entity, Equatable;

import 'measure.dart';

enum Aisle {
  produce('Fruit and veg'),
  protein('Meat and fish'),
  dairy('Dairy and eggs'),
  bakery('Bakery'),
  pantry('Pantry'),
  spice('Herbs and spices'),
  other('Other');

  const Aisle(this.label);

  final String label;
}

class Ingredient extends Equatable {
  const Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
    this.aisle = Aisle.other,
  });

  final String name;

  /// Quantity for the recipe's base servings; zero means "to taste".
  final double amount;
  final String unit;
  final Aisle aisle;

  double amountFor(int servings, int baseServings) =>
      amount <= 0 || baseServings <= 0 ? 0 : amount * servings / baseServings;

  /// Human-readable quantity for [servings], using kitchen fractions.
  String quantityFor(
    int servings,
    int baseServings, [
    MeasureSystem system = MeasureSystem.metric,
  ]) => formatQuantity(amountFor(servings, baseServings), unit, system);

  @override
  List<Object?> get props => [name, amount, unit, aisle];
}

class CookStep extends Equatable {
  const CookStep({required this.text, this.minutes = 0});

  final String text;

  /// Timer length; zero when the step needs no timer.
  final int minutes;

  @override
  List<Object?> get props => [text, minutes];
}

class Recipe extends Entity {
  const Recipe({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.color,
    required this.art,
    required this.tags,
    required this.favourite,
    required this.isMine,
    required this.ingredients,
    required this.steps,
    this.notes = '',
  });

  static const categories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Dessert',
    'Baking',
  ];
  static const difficulties = ['Easy', 'Medium', 'Hard'];
  static const allTags = [
    'Vegetarian',
    'Vegan',
    'Gluten free',
    'High protein',
    'Freezer friendly',
  ];

  @override
  final String id;
  final String title;
  final String summary;
  final String category;
  final int minutes;
  final int servings;
  final String difficulty;
  final int color;

  /// Illustration key.
  final String art;
  final List<String> tags;
  final bool favourite;

  /// Written by the user, so it can be edited and deleted.
  final bool isMine;
  final List<Ingredient> ingredients;
  final List<CookStep> steps;

  /// Private notes such as "less salt next time".
  final String notes;

  /// Matches the title, tags or any ingredient.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return title.toLowerCase().contains(q) ||
        tags.any((t) => t.toLowerCase().contains(q)) ||
        ingredients.any((i) => i.name.toLowerCase().contains(q));
  }

  /// Ingredients named in [step], so cook mode can show their quantities.
  List<Ingredient> ingredientsIn(CookStep step) {
    final words = _words(step.text);
    return ingredients
        .where(
          (i) => _words(i.name).any((w) => w.length > 3 && words.contains(w)),
        )
        .toList();
  }

  static Set<String> _words(String text) => {
    for (final w in text.toLowerCase().split(RegExp('[^a-z]+')))
      if (w.isNotEmpty)
        w.length > 3 && w.endsWith('s') ? w.substring(0, w.length - 1) : w,
  };

  Recipe copyWith({bool? favourite, String? notes}) => Recipe(
    id: id,
    title: title,
    summary: summary,
    category: category,
    minutes: minutes,
    servings: servings,
    difficulty: difficulty,
    color: color,
    art: art,
    tags: tags,
    favourite: favourite ?? this.favourite,
    isMine: isMine,
    ingredients: ingredients,
    steps: steps,
    notes: notes ?? this.notes,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    summary,
    category,
    minutes,
    servings,
    difficulty,
    color,
    art,
    tags,
    favourite,
    isMine,
    ingredients,
    steps,
    notes,
  ];
}
