import 'package:simmer/core/core.dart';

import '../domain/clock.dart';
import '../domain/meal_plan.dart';
import 'recipe_seed.dart';

final DateTime _now = Clock.now();

DateTime _day(int offset) => DateTime(_now.year, _now.month, _now.day + offset);

final MockSeed mockSeed = {
  'recipes': recipeSeed,
  'meals': _meals,
  'shopping': _shopping,
  'journal': _journal,
  'cookbooks': [
    _book('b1', 'Weeknight rescue', 0xFFD9822B, ['1', '7', '10', '11', '17']),
    _book('b2', 'Sunday slow', 0xFFA63A2B, ['2', '14', '15']),
    _book('b3', 'Lunch boxes', 0xFF3F7F5A, ['5', '6', '16']),
    _book('b4', 'For guests', 0xFF7A4E8A, ['8', '9', '12', '18']),
  ],
};

Json _book(String id, String name, int color, List<String> recipes) => {
  'id': id,
  'name': name,
  'color': color,
  'recipeIds': recipes,
};

/// Offset from the first day of this week, slot, recipe id, servings.
const List<(int, String, String, int)> _plan = [
  (0, 'dinner', '11', 4),
  (1, 'breakfast', '3', 2),
  (1, 'dinner', '7', 3),
  (2, 'lunch', '16', 2),
  (2, 'dinner', '1', 2),
  (3, 'dinner', '10', 2),
  (4, 'breakfast', '4', 2),
  (4, 'dinner', '12', 4),
  (5, 'dinner', '15', 6),
  (6, 'lunch', '6', 4),
  (6, 'dinner', '2', 4),
  (-7, 'dinner', '6', 4),
  (-6, 'dinner', '1', 2),
  (-5, 'lunch', '5', 2),
  (-4, 'dinner', '17', 1),
  (-2, 'dinner', '12', 4),
  (-1, 'breakfast', '13', 2),
  (-1, 'dinner', '2', 4),
];

final List<Json> _meals = [
  for (final (i, (offset, slot, recipe, servings)) in _plan.indexed)
    () {
      final monday = weekOf(_now).first;
      final date = DateTime(monday.year, monday.month, monday.day + offset);
      return {
        'id': 'm$i',
        'date': date.toIso8601String(),
        'slot': slot,
        'recipeId': recipe,
        'servings': servings,
        'cooked': date.isBefore(_day(0)),
      };
    }(),
];

/// Name, amount, unit, aisle, checked, recipe title.
const List<(String, num, String, String, bool, String)> _items = [
  ('Salmon fillets', 2, '', 'protein', false, 'Ginger Salmon Parcels'),
  ('Pak choi', 2, '', 'produce', false, 'Ginger Salmon Parcels'),
  ('Fresh ginger', 20, 'g', 'produce', false, 'Ginger Salmon Parcels'),
  ('Potatoes', 1600, 'g', 'produce', false, 'Gran\'s Lentil Pie'),
  ('Lemon', 1, '', 'produce', true, 'Sheet Pan Harissa Chicken'),
  ('Chicken thighs', 8, '', 'protein', false, 'Sheet Pan Harissa Chicken'),
  ('Cheddar', 80, 'g', 'dairy', false, 'Gran\'s Lentil Pie'),
  ('Butter', 110, 'g', 'dairy', true, 'Brown Butter Gnocchi'),
  ('Parmesan', 40, 'g', 'dairy', false, 'Brown Butter Gnocchi'),
  ('Harissa paste', 3, 'tbsp', 'pantry', false, 'Sheet Pan Harissa Chicken'),
  ('Green lentils', 400, 'g', 'pantry', true, 'Gran\'s Lentil Pie'),
  ('Sage leaves', 12, '', 'spice', false, 'Brown Butter Gnocchi'),
  ('Kitchen roll', 0, '', 'other', false, ''),
];

final List<Json> _shopping = [
  for (final (i, (name, amount, unit, aisle, checked, recipe))
      in _items.indexed)
    {
      'id': 's$i',
      'name': name,
      'amount': amount,
      'unit': unit,
      'aisle': aisle,
      'checked': checked,
      'recipes': [if (recipe.isNotEmpty) recipe],
    },
];

/// Days ago, recipe id, rating, note.
const List<(int, String, int, String)> _cooks = [
  (1, '7', 5, 'Extra lime. Kids had thirds.'),
  (2, '11', 4, ''),
  (3, '2', 5, 'Froze four portions.'),
  (4, '12', 4, 'Potatoes needed ten more minutes.'),
  (6, '17', 4, ''),
  (8, '1', 5, 'Sage from the balcony!'),
  (9, '6', 4, ''),
  (11, '14', 5, 'Best crumb so far. 90 percent water next time.'),
  (13, '3', 4, ''),
  (16, '10', 5, ''),
  (18, '11', 5, 'Added spinach at the end.'),
  (22, '9', 4, ''),
  (24, '2', 5, ''),
  (27, '4', 3, 'Eggs a bit overdone, four minutes is enough.'),
  (31, '7', 4, ''),
  (34, '14', 4, ''),
  (37, '1', 4, ''),
  (43, '15', 5, 'Tasted right.'),
  (46, '3', 4, ''),
  (52, '8', 5, 'For the neighbours. Got the tin back empty.'),
];

final List<Json> _journal = [
  for (final (i, (days, recipe, rating, note)) in _cooks.indexed)
    {
      'id': 'j$i',
      'recipeId': recipe,
      'title': recipeSeed.firstWhere((r) => r['id'] == recipe)['title'],
      'cookedAt': _day(-days).add(const Duration(hours: 19)).toIso8601String(),
      'servings': recipe == '17' ? 1 : 4,
      'rating': rating,
      'note': note,
    },
];
