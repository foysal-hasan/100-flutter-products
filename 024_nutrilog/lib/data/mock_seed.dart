import 'package:nutrilog/core/core.dart';

import '../domain/nutrition.dart';
import 'food_seed.dart';
import 'recipe_seed.dart';

DateTime _day(int daysAgo, [int hour = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour);
}

int _index(String name) => foodSeed.indexWhere((f) => f.$1 == name);

Json _macros(int index, [double grams = 100]) {
  final (_, _, _, protein, carbs, fat, fiber, sugar, sodium) = foodSeed[index];
  final k = grams / 100;
  return {
    'protein': protein * k,
    'carbs': carbs * k,
    'fat': fat * k,
    'fiber': fiber * k,
    'sugar': sugar * k,
    'sodium': sodium * k,
  };
}

Json _entry(int daysAgo, String meal, String food, int grams) => {
  'id': 'e$daysAgo-$meal-${_index(food)}',
  'name': food,
  'meal': meal,
  'date': _day(daysAgo, 12).toIso8601String(),
  'grams': grams,
  'foodId': 'f${_index(food)}',
  ..._macros(_index(food), grams.toDouble()),
};

Json _recipeEntry(int daysAgo, String meal, int recipe, [double portions = 1]) {
  final (name, servings, _, _, ingredients, _) = recipeSeed[recipe];
  final total = <String, double>{};
  var grams = 0;
  for (final MapEntry(:key, :value) in ingredients.entries) {
    grams += value;
    for (final m in _macros(_index(key), value.toDouble()).entries) {
      total[m.key] = (total[m.key] ?? 0) + (m.value as num);
    }
  }
  return {
    'id': 'e$daysAgo-$meal-r$recipe',
    'name': name,
    'meal': meal,
    'date': _day(daysAgo, 12).toIso8601String(),
    'grams': (grams / servings * portions).round(),
    'recipeId': 'r$recipe',
    for (final m in total.entries) m.key: m.value / servings * portions,
  };
}

List<Json> _pastDay(int day) => [
  if (day % 3 == 0)
    _recipeEntry(day, 'breakfast', 1)
  else ...[
    _entry(
      day,
      'breakfast',
      day.isEven ? 'Rolled oats' : 'Eggs',
      day.isEven ? 60 : 110,
    ),
    _entry(
      day,
      'breakfast',
      day.isEven ? 'Banana' : 'Sourdough bread',
      day.isEven ? 120 : 70,
    ),
  ],
  if (day % 4 == 1)
    _recipeEntry(day, 'lunch', 3)
  else if (day % 4 == 2)
    _recipeEntry(day, 'lunch', 5)
  else ...[
    _entry(day, 'lunch', day.isEven ? 'Tuna in water' : 'Chicken breast', 130),
    _entry(day, 'lunch', 'Wholewheat pasta', 180 + day % 5 * 15),
    _entry(day, 'lunch', 'Garden salad', 150),
  ],
  _recipeEntry(
    day,
    'dinner',
    const [0, 2, 4, 3][day % 4],
    day % 5 == 0 ? 1.5 : 1,
  ),
  _entry(
    day,
    'snack',
    const ['Almonds', 'Greek yogurt', 'Dark chocolate', 'Apple'][day % 4],
    const [35, 200, 40, 180][day % 4],
  ),
  if (day % 6 == 0) _entry(day, 'snack', 'Dark chocolate', 90),
];

final MockSeed mockSeed = {
  'targets': [
    for (final (daysAgo, protein, carbs, fat) in const [
      (60, 95, 240, 65),
      (18, 109, 205, 58),
    ])
      {
        'id': dayKey(_day(daysAgo)),
        'from': _day(daysAgo).toIso8601String(),
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      },
  ],
  'foods': [
    for (final (i, f) in foodSeed.indexed)
      {
        'id': 'f$i',
        'name': f.$1,
        'category': f.$2,
        'serving': f.$3,
        'favorite': const {0, 7, 17, 22, 25}.contains(i),
        ..._macros(i),
      },
    {
      'id': 'fc1',
      'name': 'Market flapjack',
      'category': Food.customCategory,
      'serving': 65,
      'custom': true,
      'protein': 6,
      'carbs': 58,
      'fat': 19,
      'fiber': 5,
      'sugar': 26,
      'sodium': 120,
    },
  ],
  'recipes': [
    for (final (i, (name, servings, minutes, color, ingredients, steps))
        in recipeSeed.indexed)
      {
        'id': 'r$i',
        'name': name,
        'servings': servings,
        'minutes': minutes,
        'color': color,
        'steps': steps,
        'ingredients': [
          for (final MapEntry(:key, :value) in ingredients.entries)
            {
              'foodId': 'f${_index(key)}',
              'name': key,
              'grams': value,
              ..._macros(_index(key)),
            },
        ],
      },
  ],
  'meals': [
    {
      'id': 'm1',
      'name': 'Weekday breakfast',
      'items': [
        _entry(0, 'breakfast', 'Rolled oats', 60),
        _entry(0, 'breakfast', 'Whole milk', 200),
        _entry(0, 'breakfast', 'Banana', 120),
      ],
    },
    {
      'id': 'm2',
      'name': 'Desk lunch',
      'items': [
        _entry(0, 'lunch', 'Sourdough bread', 100),
        _entry(0, 'lunch', 'Hummus', 60),
        _entry(0, 'lunch', 'Carrots', 100),
      ],
    },
  ],
  'entries': [
    _entry(0, 'breakfast', 'Rolled oats', 60),
    _entry(0, 'breakfast', 'Blueberries', 100),
    _entry(0, 'breakfast', 'Greek yogurt', 170),
    _recipeEntry(0, 'lunch', 3),
    _entry(0, 'snack', 'Almonds', 30),
    for (var day = 1; day <= 34; day++)
      if (day != 26) ..._pastDay(day),
    // Meals planned for the days ahead.
    _recipeEntry(-1, 'breakfast', 1),
    _recipeEntry(-1, 'dinner', 0),
    _recipeEntry(-2, 'lunch', 5),
    _recipeEntry(-2, 'dinner', 2),
    _entry(-3, 'breakfast', 'Eggs', 110),
    _recipeEntry(-3, 'dinner', 0),
  ],
  'workouts': [
    for (final (daysAgo, name, minutes, calories) in const [
      (0, 'Walking', 35, 146),
      (1, 'Cycling', 40, 324),
      (3, 'Yoga', 45, 150),
      (4, 'Running', 28, 327),
      (7, 'Swimming', 40, 286),
      (9, 'Walking', 60, 250),
      (11, 'Running', 32, 373),
      (15, 'Strength training', 45, 268),
    ])
      {
        'id': 'x$daysAgo',
        'name': name,
        'minutes': minutes,
        'calories': calories,
        'date': _day(daysAgo, 8).toIso8601String(),
      },
  ],
  'weighins': [
    for (final (i, kg) in const [
      67.8, 68.1, 68.0, 68.5, 68.4, 68.9, 69.3, 69.0, 69.6, 70.1, 69.9, 70.4, //
    ].indexed)
      {
        'id': dayKey(_day(i * 5 + 1)),
        'date': _day(i * 5 + 1, 7).toIso8601String(),
        'kg': kg,
      },
  ],
  'shopping': [
    {
      'id': 'manual-1',
      'name': 'Baking paper',
      'grams': 0,
      'done': false,
      'manual': true,
    },
    {
      'id': 'need-coconut-milk',
      'name': 'Coconut milk',
      'grams': 400,
      'done': true,
      'manual': false,
    },
  ],
};
