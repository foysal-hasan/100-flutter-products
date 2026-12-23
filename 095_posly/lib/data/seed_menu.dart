import 'package:posly/core/core.dart';

/// Id, name, category, price in cents, option groups and tracked stock.
const seedMenu = <(String, String, String, int, List<String>, int?)>[
  ('i1', 'Espresso', 'Coffee', 280, [], null),
  ('i2', 'Flat white', 'Coffee', 390, ['g1', 'g2', 'g3'], null),
  ('i3', 'Cappuccino', 'Coffee', 380, ['g1', 'g2', 'g3'], null),
  ('i4', 'Iced latte', 'Coffee', 450, ['g2', 'g3'], null),
  ('i13', 'Filter coffee', 'Coffee', 310, ['g1'], null),
  ('i14', 'Mocha', 'Coffee', 440, ['g1', 'g2', 'g3'], null),
  ('i5', 'Breakfast tea', 'Tea', 290, [], null),
  ('i6', 'Mint tea', 'Tea', 310, [], null),
  ('i15', 'Chai latte', 'Tea', 420, ['g1', 'g2'], null),
  ('i7', 'Butter croissant', 'Bakery', 320, ['g4'], 14),
  ('i8', 'Cinnamon bun', 'Bakery', 375, ['g4'], 4),
  ('i9', 'Banana bread', 'Bakery', 350, ['g4'], 9),
  ('i16', 'Almond cookie', 'Bakery', 260, [], 0),
  ('i10', 'Tomato soup', 'Lunch', 720, [], 11),
  ('i11', 'Halloumi wrap', 'Lunch', 895, ['g5'], 3),
  ('i12', 'Garden salad', 'Lunch', 840, ['g5'], 8),
  ('i17', 'Grilled cheese', 'Lunch', 780, ['g5'], 12),
];

final List<Json> seedItems = [
  for (final (id, name, category, price, groups, stock) in seedMenu)
    {
      'id': id,
      'name': name,
      'category': category,
      'priceCents': price,
      'groupIds': groups,
      'stock': stock,
      'isActive': true,
    },
];

Json _group(
  String id,
  String name,
  Map<String, int> options, {
  bool single = true,
}) => {
  'id': id,
  'name': name,
  'isSingle': single,
  'options': [
    for (final MapEntry(:key, :value) in options.entries)
      {'name': key, 'priceCents': value},
  ],
};

final List<Json> seedGroups = [
  _group('g1', 'Size', {'Regular': 0, 'Large': 70}),
  _group('g2', 'Milk', {'Whole milk': 0, 'Oat milk': 50, 'Soy milk': 40}),
  _group('g3', 'Extras', {
    'Extra shot': 80,
    'Vanilla syrup': 60,
    'Decaf': 0,
  }, single: false),
  _group('g4', 'Serve', {'As it is': 0, 'Warmed up': 0}),
  _group('g5', 'Sides', {
    'Bread': 120,
    'Hummus': 180,
    'Side salad': 250,
  }, single: false),
];

Json _customer(String id, String name, int points, [String note = '']) => {
  'id': id,
  'name': name,
  'phone': '+1 555 04${id.substring(1).padLeft(2, '0')}',
  'points': points,
  'note': note,
};

final List<Json> seedCustomers = [
  _customer('c1', 'Lena Fischer', 128, 'Oat milk, always'),
  _customer('c2', 'Tobias Grant', 64),
  _customer('c3', 'Amira Nasser', 212, 'Nut allergy'),
  _customer('c4', 'Felix Okoro', 18),
  _customer('c5', 'Greta Sandberg', 97, 'Collects for the office on Fridays'),
  _customer('c6', 'Hugo Marsh', 41),
  _customer('c7', 'Ines Duarte', 156),
  _customer('c8', 'Paul Whitaker', 7),
  _customer('c9', 'Sora Tanaka', 83, 'Student'),
  _customer('c10', 'Vera Novak', 102),
];
