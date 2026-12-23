import 'package:unitly/core/core.dart';

String _ago(int hours) =>
    DateTime.now().subtract(Duration(hours: hours)).toIso8601String();

const _favourites = [
  ('length', 'km', 'mi'),
  ('mass', 'kg', 'lb'),
  ('temperature', '°C', '°F'),
  ('volume', 'cup', 'mL'),
  ('fuel', 'L/100km', 'mpg'),
  ('area', 'm²', 'ft²'),
];

const _conversions = [
  ('length', 'km', 'mi', 42.195, 1, 'Marathon'),
  ('temperature', '°F', '°C', 350, 3, 'Oven for the lasagne'),
  ('mass', 'lb', 'kg', 165, 6, ''),
  ('volume', 'cup', 'mL', 2.5, 9, ''),
  ('speed', 'km/h', 'mph', 120, 27, ''),
  ('data', 'GiB', 'GB', 16, 30, ''),
  ('fuel', 'mpg', 'L/100km', 38, 33, 'Rental car'),
  ('area', 'ac', 'm²', 3, 52, ''),
  ('pressure', 'psi', 'bar', 32, 54, 'Bike tyres'),
  ('length', 'in', 'cm', 55, 57, 'TV for the living room'),
  ('energy', 'kcal', 'kJ', 2100, 76, ''),
  ('power', 'hp', 'kW', 150, 79, ''),
  ('time', 'wk', 'h', 2, 80, ''),
  ('volume', 'gal', 'L', 13.2, 102, 'Fuel tank'),
  ('mass', 'oz', 'g', 12, 125, ''),
  ('area', 'ft²', 'm²', 860, 149, 'Flat in the listing'),
];

const _units = [
  ('count', 'Box of tiles', 'box', 14.0, 'pcs'),
  ('length', 'My step', 'step', 74.0, 'cm'),
  ('volume', 'Blue mug', 'mug', 330.0, 'mL'),
];

const _projects = [
  (
    'Bookshelf',
    'length',
    'cm',
    5,
    [
      ('Side panels', 72.0, 'in', 2),
      ('Shelves', 80.0, 'cm', 5),
      ('Back rails', 31.5, 'in', 3),
      ('Trim', 2.4, 'm', 1),
    ],
  ),
  (
    'Living room paint',
    'area',
    'm²',
    49,
    [
      ('Long walls', 12.5, 'm²', 2),
      ('Short walls', 96.0, 'ft²', 2),
      ('Ceiling', 20.0, 'm²', 1),
    ],
  ),
  (
    'Suitcase weight',
    'mass',
    'kg',
    120,
    [
      ('Empty case', 3.2, 'kg', 1),
      ('Clothes', 14.0, 'lb', 1),
      ('Shoes', 850.0, 'g', 2),
      ('Books', 1.5, 'lb', 3),
      ('Wash bag', 1.1, 'kg', 1),
    ],
  ),
  (
    'Morning walks',
    'length',
    'km',
    170,
    [
      ('To the station', 1450.0, 'step', 5),
      ('Park loop', 1.9, 'mi', 2),
      ('School run', 900.0, 'm', 5),
    ],
  ),
];

const _recipes = [
  (
    'Blueberry pancakes',
    4,
    null,
    [
      ('Plain flour', 1.5, 'cup', 'flour'),
      ('Baking powder', 1.0, 'tbsp', 'bakingPowder'),
      ('White sugar', 2.0, 'tbsp', 'sugar'),
      ('Milk', 1.25, 'cup', 'milk'),
      ('Eggs', 2.0, '', null),
      ('Melted butter', 3.0, 'tbsp', 'butter'),
      ('Blueberries', 150.0, 'g', null),
    ],
  ),
  (
    'Oat cookies',
    24,
    180,
    [
      ('Butter', 225.0, 'g', 'butter'),
      ('Brown sugar', 1.0, 'cup', 'brownSugar'),
      ('White sugar', 0.5, 'cup', 'sugar'),
      ('Eggs', 2.0, '', null),
      ('Plain flour', 190.0, 'g', 'flour'),
      ('Rolled oats', 3.0, 'cup', 'oats'),
      ('Chocolate chips', 1.0, 'cup', 'chocolate'),
      ('Table salt', 0.5, 'tsp', 'salt'),
    ],
  ),
  (
    'Lemon yogurt cake',
    8,
    170,
    [
      ('Yogurt', 1.0, 'cup', 'yogurt'),
      ('White sugar', 200.0, 'g', 'sugar'),
      ('Oil', 0.5, 'cup', 'oil'),
      ('Eggs', 3.0, '', null),
      ('Plain flour', 250.0, 'g', 'flour'),
      ('Lemons', 2.0, '', null),
    ],
  ),
];

final MockSeed mockSeed = {
  'favourites': [
    for (final (i, (category, from, to)) in _favourites.indexed)
      {'id': 'f$i', 'category': category, 'from': from, 'to': to},
  ],
  'conversions': [
    for (final (i, (category, from, to, value, hours, note))
        in _conversions.indexed)
      {
        'id': 'c$i',
        'category': category,
        'from': from,
        'to': to,
        'value': value,
        'createdAt': _ago(hours),
        'note': note,
      },
  ],
  'units': [
    for (final (i, (category, name, symbol, amount, of)) in _units.indexed)
      {
        'id': 'u$i',
        'category': category,
        'name': name,
        'symbol': symbol,
        'amount': amount,
        'of': of,
      },
  ],
  'projects': [
    for (final (i, (name, category, target, hours, items)) in _projects.indexed)
      {
        'id': 'p$i',
        'name': name,
        'category': category,
        'target': target,
        'updatedAt': _ago(hours),
        'items': [
          for (final (n, (name, value, unit, quantity)) in items.indexed)
            {
              'id': 'p$i-$n',
              'name': name,
              'value': value,
              'unit': unit,
              'quantity': quantity,
            },
        ],
      },
  ],
  'recipes': [
    for (final (i, (name, servings, oven, lines)) in _recipes.indexed)
      {
        'id': 'r$i',
        'name': name,
        'servings': servings,
        'ovenCelsius': oven,
        'lines': [
          for (final (name, amount, unit, ingredient) in lines)
            {
              'name': name,
              'amount': amount,
              'unit': unit,
              'ingredient': ingredient,
            },
        ],
      },
  ],
};
