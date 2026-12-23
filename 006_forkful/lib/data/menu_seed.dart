import 'package:forkful/core/core.dart';

/// Parses one dish per line:
/// `name|description|cents|section|artwork|kcal|flags`.
/// Flags: v vegetarian, V vegan, g gluten free, h halal, p popular, x sold out.
List<Json> buildMenu(String restaurantId, String table) => [
  for (final (i, line) in table.trim().split('\n').indexed)
    _dish('$restaurantId-${i + 1}', line.split('|')),
];

Json _dish(String id, List<String> cells) {
  final flags = cells[6];
  return {
    'id': id,
    'name': cells[0],
    'description': cells[1],
    'price': int.parse(cells[2]),
    'section': cells[3],
    'art': cells[4],
    'kcal': int.parse(cells[5]),
    'diets': [
      if (flags.contains('v')) 'vegetarian',
      if (flags.contains('V')) 'vegan',
      if (flags.contains('g')) 'glutenFree',
      if (flags.contains('h')) 'halal',
    ],
    'popular': flags.contains('p'),
    'soldOut': flags.contains('x'),
    'groups': _groups[cells[4]] ?? const <Json>[],
  };
}

Json _group(String id, String name, int min, int max, List<Json> options) => {
  'id': id,
  'name': name,
  'min': min,
  'max': max,
  'options': options,
};

Json _option(String id, String name, [int price = 0]) => {
  'id': id,
  'name': name,
  'price': price,
};

final Map<String, List<Json>> _groups = {
  'burger': [
    _group('bun', 'Choose your bun', 1, 1, [
      _option('brioche', 'Brioche'),
      _option('sesame', 'Toasted sesame'),
      _option('lettuce', 'Lettuce wrap'),
    ]),
    _group('extras', 'Extras', 0, 3, [
      _option('cheese', 'Extra cheese', 150),
      _option('bacon', 'Smoked bacon', 225),
      _option('avocado', 'Avocado', 200),
      _option('egg', 'Fried egg', 175),
    ]),
  ],
  'pizza': [
    _group('size', 'Size', 1, 1, [
      _option('s10', '10 inch'),
      _option('s12', '12 inch', 300),
      _option('s14', '14 inch', 550),
    ]),
    _group('toppings', 'Add toppings', 0, 4, [
      _option('burrata', 'Burrata', 325),
      _option('olives', 'Black olives', 125),
      _option('chilli', 'Hot honey', 100),
      _option('mushroom', 'Mushrooms', 150),
    ]),
  ],
  'ramen': [
    _group('spice', 'Spice level', 1, 1, [
      _option('mild', 'Mild'),
      _option('medium', 'Medium'),
      _option('hot', 'Hot'),
    ]),
    _group('ramen_extras', 'Extras', 0, 3, [
      _option('egg2', 'Marinated egg', 175),
      _option('noodles', 'Extra noodles', 200),
      _option('nori', 'Nori sheets', 100),
    ]),
  ],
  'curry': [
    _group('heat', 'Heat', 1, 1, [
      _option('gentle', 'Gentle'),
      _option('classic', 'Classic'),
      _option('fiery', 'Fiery'),
    ]),
    _group('sides', 'On the side', 0, 3, [
      _option('naan', 'Garlic naan', 350),
      _option('raita', 'Cucumber raita', 200),
      _option('rice', 'Extra rice', 250),
    ]),
  ],
  'bowl': [
    _group('base', 'Base', 1, 1, [
      _option('brown', 'Brown rice'),
      _option('quinoa', 'Quinoa', 100),
      _option('greens', 'Mixed greens'),
    ]),
    _group('protein', 'Add protein', 0, 2, [
      _option('tofu', 'Sesame tofu', 250),
      _option('chicken', 'Grilled chicken', 350),
      _option('salmon', 'Seared salmon', 450),
    ]),
  ],
  'taco': [
    _group('salsa', 'Salsa', 1, 1, [
      _option('verde', 'Verde'),
      _option('roja', 'Roja'),
      _option('mango', 'Mango habanero'),
    ]),
    _group('taco_extras', 'Extras', 0, 2, [
      _option('guac', 'Guacamole', 225),
      _option('crema', 'Lime crema', 100),
    ]),
  ],
  'fries': [
    _group('dip', 'Dip', 0, 2, [
      _option('aioli', 'Garlic aioli', 100),
      _option('hotsauce', 'House hot sauce', 75),
      _option('truffle', 'Truffle mayo', 150),
    ]),
  ],
};
