import 'package:nutrilog/core/core.dart';

/// Nutrients of a portion. Grams, except sodium in milligrams.
class Macros extends Equatable {
  const Macros({
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sugar = 0,
    this.sodium = 0,
  });

  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;

  /// Atwater factors: 4 kcal/g protein and carbs, 9 kcal/g fat.
  int get calories => (protein * 4 + carbs * 4 + fat * 9).round();

  Macros operator +(Macros other) => Macros(
    protein: protein + other.protein,
    carbs: carbs + other.carbs,
    fat: fat + other.fat,
    fiber: fiber + other.fiber,
    sugar: sugar + other.sugar,
    sodium: sodium + other.sodium,
  );

  Macros operator *(double factor) => Macros(
    protein: protein * factor,
    carbs: carbs * factor,
    fat: fat * factor,
    fiber: fiber * factor,
    sugar: sugar * factor,
    sodium: sodium * factor,
  );

  /// Explains why values per 100 g are impossible, or null.
  String? get problemPer100g {
    if (protein + carbs + fat > 100) {
      return 'Macros cannot exceed 100 g per 100 g';
    }
    if (sugar + fiber > carbs + 0.05) {
      return 'Sugar and fibre are part of carbs';
    }
    return null;
  }

  @override
  List<Object?> get props => [protein, carbs, fat, fiber, sugar, sodium];
}

class Food extends Entity {
  const Food({
    required this.id,
    required this.name,
    required this.category,
    required this.servingGrams,
    required this.per100g,
    this.custom = false,
    this.favorite = false,
  });

  static const customCategory = 'My foods';

  @override
  final String id;
  final String name;
  final String category;
  final int servingGrams;
  final Macros per100g;

  /// Only foods the user created can be edited or deleted.
  final bool custom;
  final bool favorite;

  Macros forGrams(int grams) => per100g * (grams / 100);

  Food withFavorite({required bool value}) => Food(
    id: id,
    name: name,
    category: category,
    servingGrams: servingGrams,
    per100g: per100g,
    custom: custom,
    favorite: value,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    servingGrams,
    per100g,
    custom,
    favorite,
  ];
}

enum Meal {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snack('Snacks');

  const Meal(this.label);

  final String label;

  static Meal forHour(int hour) => switch (hour) {
    < 11 => breakfast,
    < 15 => lunch,
    < 18 => snack,
    _ => dinner,
  };
}

class FoodEntry extends Entity {
  const FoodEntry({
    required this.id,
    required this.name,
    required this.meal,
    required this.date,
    required this.grams,
    required this.macros,
    this.foodId,
    this.recipeId,
  });

  @override
  final String id;
  final String name;
  final Meal meal;
  final DateTime date;

  /// Zero for quick calorie entries without a weight.
  final int grams;
  final Macros macros;
  final String? foodId;
  final String? recipeId;

  /// Same food with macros rescaled to [value] grams.
  FoodEntry withGrams(int value) => FoodEntry(
    id: id,
    name: name,
    meal: meal,
    date: date,
    grams: value,
    macros: grams == 0 ? macros : macros * (value / grams),
    foodId: foodId,
    recipeId: recipeId,
  );

  FoodEntry copyTo({
    required String id,
    required DateTime date,
    required Meal meal,
  }) => FoodEntry(
    id: id,
    name: name,
    meal: meal,
    date: date,
    grams: grams,
    macros: macros,
    foodId: foodId,
    recipeId: recipeId,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    meal,
    date,
    grams,
    macros,
    foodId,
    recipeId,
  ];
}

/// Daily targets that apply from [from] until the next change, so that past
/// days keep the targets they had.
class Targets extends Entity {
  const Targets({required this.from, required this.macros});

  static final fallback = Targets(
    from: DateTime(2000),
    macros: const Macros(protein: 120, carbs: 230, fat: 65),
  );

  final DateTime from;
  final Macros macros;

  @override
  String get id => dayKey(from);

  @override
  List<Object?> get props => [from, macros];
}

String dayKey(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

DateTime addDays(DateTime day, int count) =>
    DateTime(day.year, day.month, day.day + count);

Macros totalMacros(Iterable<FoodEntry> entries) =>
    entries.fold(const Macros(), (sum, e) => sum + e.macros);

double ratio(num value, num target) => target <= 0 ? 0 : value / target;
