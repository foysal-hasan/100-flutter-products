import 'package:hydrate/core/core.dart';

import '../domain/hydration.dart';

DateTime _day(int daysAgo) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo);
}

Json _drink(int daysAgo, int hour, String beverage, int ml) {
  final now = DateTime.now();
  final day = _day(daysAgo);
  final planned = DateTime(
    day.year,
    day.month,
    day.day,
    hour,
    (daysAgo * 13 + hour * 7) % 60,
  );
  return {
    'id': 'd$daysAgo-$hour',
    'beverageId': beverage,
    'ml': ml,
    // Before noon, today's drinks are squeezed into the hours already passed.
    'at':
        (planned.isAfter(now)
                ? day.add(now.difference(day) * (hour / 12))
                : planned)
            .toIso8601String(),
  };
}

Json _beverage(
  String id,
  String name,
  double factor,
  String icon,
  int color, {
  double caffeine = 0,
  double sugar = 0,
  bool custom = false,
}) => {
  'id': id,
  'name': name,
  'factor': factor,
  'icon': icon,
  'color': color,
  'caffeine': caffeine,
  'sugar': sugar,
  'custom': custom,
  'archived': false,
};

/// Evening top-ups that decide whether a day reaches the goal.
const _evening = [600, 750, 500, 650, 550, 100, 700, 550, 800, 450, 150, 620];

final MockSeed mockSeed = {
  'beverages': [
    _beverage('water', 'Water', 1, 'water', 0xFF0EA5E9),
    _beverage('sparkling', 'Sparkling water', 1, 'bubbles', 0xFF38BDF8),
    _beverage('herbal', 'Herbal tea', 1, 'tea', 0xFF65A30D),
    _beverage('tea', 'Black tea', 0.95, 'tea', 0xFFB45309, caffeine: 20),
    _beverage('coffee', 'Coffee', 0.9, 'coffee', 0xFF78533A, caffeine: 40),
    _beverage('espresso', 'Espresso', 0.8, 'coffee', 0xFF4A3225, caffeine: 200),
    _beverage('juice', 'Orange juice', 0.85, 'glass', 0xFFF59E0B, sugar: 9),
    _beverage('milk', 'Milk', 0.95, 'glass', 0xFF94A3B8, sugar: 5),
    _beverage(
      'cola',
      'Cola',
      0.85,
      'can',
      0xFFDC2626,
      caffeine: 10,
      sugar: 10.6,
    ),
    _beverage('coconut', 'Coconut water', 0.95, 'glass', 0xFF14B8A6, sugar: 4),
    _beverage('beer', 'Beer', 0.4, 'glass', 0xFFD97706),
    _beverage(
      'run_mix',
      'Lemon run mix',
      1,
      'sport',
      0xFF8B5CF6,
      sugar: 3,
      custom: true,
    ),
  ],
  'cups': [
    {'id': 'c1', 'name': 'Glass', 'ml': 250, 'beverageId': 'water'},
    {'id': 'c2', 'name': 'Bottle', 'ml': 500, 'beverageId': 'water'},
    {'id': 'c3', 'name': 'Mug', 'ml': 240, 'beverageId': 'coffee'},
    {'id': 'c4', 'name': 'Teapot', 'ml': 400, 'beverageId': 'herbal'},
  ],
  'goals': [
    for (final (daysAgo, ml) in const [(60, 2000), (24, 2200)])
      {
        'id': dayKey(_day(daysAgo)),
        'from': _day(daysAgo).toIso8601String(),
        'ml': ml,
      },
  ],
  'boosts': [
    for (final (daysAgo, active, hot) in const [
      (2, 30, false),
      (8, 45, false),
      (15, 0, true),
      (16, 0, true),
      (23, 60, false),
    ])
      {
        'id': dayKey(_day(daysAgo)),
        'day': _day(daysAgo).toIso8601String(),
        'activeMinutes': active,
        'hot': hot,
        'unwell': false,
      },
  ],
  'drinks': [
    _drink(0, 7, 'water', 350),
    _drink(0, 9, 'coffee', 240),
    _drink(0, 11, 'water', 500),
    for (var day = 1; day <= 48; day++) ...[
      _drink(day, 7, 'water', day % 4 == 0 ? 300 : 500),
      if (day % 6 != 0)
        _drink(
          day,
          9,
          day % 5 == 0 ? 'espresso' : 'coffee',
          day % 5 == 0 ? 60 : 240,
        ),
      _drink(day, 11, day.isEven ? 'tea' : 'sparkling', 300),
      _drink(day, 13, 'water', 500),
      _drink(
        day,
        16,
        const ['juice', 'coconut', 'cola', 'milk', 'herbal'][day % 5],
        250,
      ),
      _drink(day, 19, 'water', _evening[day % _evening.length]),
      if (day == 2 || day == 8 || day == 23) _drink(day, 18, 'run_mix', 600),
      if (day % 7 == 5) _drink(day, 21, 'beer', 330),
    ],
  ],
};
