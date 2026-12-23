import 'package:nutrilog/core/core.dart';

import '../domain/nutrition.dart';
import '../domain/profile.dart';
import '../domain/recipe.dart';
import '../domain/shopping.dart';

List<Json> _list(Object? json) =>
    (json as List<dynamic>? ?? const []).cast<Json>();

RestRepository<Food> foodRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/foods',
  fromJson: (json) => Food(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    servingGrams: json['serving'] as int,
    per100g: _macrosFromJson(json),
    custom: json['custom'] as bool? ?? false,
    favorite: json['favorite'] as bool? ?? false,
  ),
  toJson: (f) => {
    'id': f.id,
    'name': f.name,
    'category': f.category,
    'serving': f.servingGrams,
    'custom': f.custom,
    'favorite': f.favorite,
    ..._macrosToJson(f.per100g),
  },
);

RestRepository<FoodEntry> entryRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/entries',
  fromJson: _entryFromJson,
  toJson: _entryToJson,
);

RestRepository<Targets> targetsRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/targets',
  fromJson: (json) => Targets(
    from: DateTime.parse(json['from'] as String),
    macros: _macrosFromJson(json),
  ),
  toJson: (t) => {
    'id': t.id,
    'from': t.from.toIso8601String(),
    ..._macrosToJson(t.macros),
  },
);

RestRepository<Recipe> recipeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/recipes',
  fromJson: (json) => Recipe(
    id: json['id'] as String,
    name: json['name'] as String,
    servings: json['servings'] as int,
    minutes: json['minutes'] as int,
    color: json['color'] as int,
    steps: (json['steps'] as List<dynamic>? ?? const []).cast<String>(),
    ingredients: [
      for (final i in _list(json['ingredients']))
        Ingredient(
          foodId: i['foodId'] as String,
          name: i['name'] as String,
          grams: i['grams'] as int,
          per100g: _macrosFromJson(i),
        ),
    ],
  ),
  toJson: (r) => {
    'id': r.id,
    'name': r.name,
    'servings': r.servings,
    'minutes': r.minutes,
    'color': r.color,
    'steps': r.steps,
    'ingredients': [
      for (final i in r.ingredients)
        {
          'foodId': i.foodId,
          'name': i.name,
          'grams': i.grams,
          ..._macrosToJson(i.per100g),
        },
    ],
  },
);

RestRepository<SavedMeal> savedMealRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/meals',
  fromJson: (json) => SavedMeal(
    id: json['id'] as String,
    name: json['name'] as String,
    items: _list(json['items']).map(_entryFromJson).toList(),
  ),
  toJson: (m) => {
    'id': m.id,
    'name': m.name,
    'items': m.items.map(_entryToJson).toList(),
  },
);

RestRepository<Workout> workoutRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/workouts',
  fromJson: (json) => Workout(
    id: json['id'] as String,
    name: json['name'] as String,
    minutes: json['minutes'] as int,
    calories: json['calories'] as int,
    date: DateTime.parse(json['date'] as String),
  ),
  toJson: (w) => {
    'id': w.id,
    'name': w.name,
    'minutes': w.minutes,
    'calories': w.calories,
    'date': w.date.toIso8601String(),
  },
);

RestRepository<WeighIn> weighInRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/weighins',
  fromJson: (json) => WeighIn(
    date: DateTime.parse(json['date'] as String),
    kg: (json['kg'] as num).toDouble(),
  ),
  toJson: (w) => {'id': w.id, 'date': w.date.toIso8601String(), 'kg': w.kg},
);

RestRepository<ShoppingMark> shoppingRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/shopping',
      fromJson: (json) => ShoppingMark(
        id: json['id'] as String,
        name: json['name'] as String,
        grams: json['grams'] as int? ?? 0,
        done: json['done'] as bool? ?? false,
        manual: json['manual'] as bool? ?? false,
      ),
      toJson: (m) => {
        'id': m.id,
        'name': m.name,
        'grams': m.grams,
        'done': m.done,
        'manual': m.manual,
      },
    );

FoodEntry _entryFromJson(Json json) => FoodEntry(
  id: json['id'] as String,
  name: json['name'] as String,
  meal: Meal.values.byName(json['meal'] as String),
  date: DateTime.parse(json['date'] as String),
  grams: json['grams'] as int,
  macros: _macrosFromJson(json),
  foodId: json['foodId'] as String?,
  recipeId: json['recipeId'] as String?,
);

Json _entryToJson(FoodEntry e) => {
  'id': e.id,
  'name': e.name,
  'meal': e.meal.name,
  'date': e.date.toIso8601String(),
  'grams': e.grams,
  'foodId': e.foodId,
  'recipeId': e.recipeId,
  ..._macrosToJson(e.macros),
};

Macros _macrosFromJson(Json json) {
  double read(String key) => (json[key] as num? ?? 0).toDouble();
  return Macros(
    protein: read('protein'),
    carbs: read('carbs'),
    fat: read('fat'),
    fiber: read('fiber'),
    sugar: read('sugar'),
    sodium: read('sodium'),
  );
}

Json _macrosToJson(Macros m) => {
  'protein': m.protein,
  'carbs': m.carbs,
  'fat': m.fat,
  'fiber': m.fiber,
  'sugar': m.sugar,
  'sodium': m.sodium,
};
