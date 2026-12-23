import 'package:forkful/core/core.dart';

import '../domain/clock.dart';
import 'restaurant_seed.dart';

final DateTime _now = Clock.now();

/// Days ago, restaurant index, dish picks as (menu index, quantity).
const List<(int, int, List<(int, int)>)> _history = [
  (2, 2, [(0, 1), (4, 1), (7, 2)]),
  (5, 9, [(1, 2), (4, 1)]),
  (9, 1, [(0, 1), (1, 1), (6, 1)]),
  (13, 5, [(0, 1), (2, 1), (6, 2)]),
  (18, 13, [(0, 2)]),
  (24, 3, [(0, 1), (3, 1), (6, 1)]),
  (29, 4, [(0, 1), (5, 1)]),
  (36, 2, [(1, 2), (4, 1)]),
  (43, 0, [(0, 1), (1, 1), (4, 2)]),
  (51, 10, [(0, 1), (1, 1)]),
  (58, 5, [(1, 2), (4, 1)]),
  (66, 9, [(3, 1), (5, 2)]),
  (74, 6, [(0, 2), (2, 1)]),
  (83, 2, [(0, 2), (6, 1)]),
  (92, 1, [(1, 2), (4, 1)]),
  (104, 7, [(0, 2), (3, 1)]),
  (115, 13, [(2, 1), (4, 1)]),
  (127, 3, [(2, 2)]),
  (139, 11, [(0, 1), (1, 1), (4, 2)]),
  (150, 5, [(0, 2), (3, 1)]),
];

final List<Json> orderSeed = [
  _order(0, 0, [(0, 1), (2, 1), (4, 1)], active: true),
  for (final (i, (days, place, picks)) in _history.indexed)
    _order(days, place, picks, index: i + 1),
];

Json _order(
  int daysAgo,
  int place,
  List<(int, int)> picks, {
  bool active = false,
  int index = 0,
}) {
  final r = restaurantSeed[place];
  final menu = r['menu'] as List<Json>;
  final items = [
    for (final (dish, quantity) in picks)
      () {
        final d = menu[dish];
        final required = [
          for (final g in d['groups'] as List<Json>)
            if (g['min'] == 1) (g['options'] as List<Json>).first,
        ];
        return {
          'dishId': d['id'],
          'name': d['name'],
          'art': d['art'],
          'quantity': quantity,
          'total': (d['price'] as int) * quantity,
          'optionIds': [for (final o in required) o['id']],
          'optionNames': [for (final o in required) o['name']],
          'note': active && dish == 0 ? 'No pickles please' : '',
        };
      }(),
  ];
  final subtotal = items.fold(0, (sum, i) => sum + (i['total']! as int));
  final evening = DateTime(
    _now.year,
    _now.month,
    _now.day - daysAgo,
    r['cuisine'] == 'Breakfast' ? 10 : 19,
    12 + index,
  );
  final cancelled = index == 7;
  final issue = index == 5;
  return {
    'id': 'o${100 - index}',
    'number': 'FK${2100 - index * 7}',
    'restaurantId': r['id'],
    'restaurantName': r['name'],
    'cuisine': r['cuisine'],
    'color': r['color'],
    'items': items,
    'subtotal': subtotal,
    'delivery': subtotal >= 4000 ? 0 : r['deliveryFee'],
    'service': (subtotal * 0.05).round().clamp(50, 400),
    'discount': index % 6 == 3 ? 500 : 0,
    'tip': index.isEven ? (subtotal * 0.1).round() : 0,
    'address': index % 5 == 4
        ? '200 Mercer Row, Floor 4'
        : '14 Harbour Street, Flat 3',
    'instructions': index % 5 == 4
        ? 'Leave with reception'
        : 'Buzzer 3, then second door on the left',
    'payment': index % 4 == 3 ? 'Mastercard ending 8210' : 'Visa ending 4242',
    'pickup': false,
    'voucherId': null,
    'placedAt': (active ? _now.subtract(const Duration(seconds: 88)) : evening)
        .toIso8601String(),
    'minutes': r['minutes'],
    'scheduledFor': null,
    'cancelledAt': cancelled
        ? evening.add(const Duration(seconds: 12)).toIso8601String()
        : null,
    'issue': issue ? 'Missing item' : null,
    'refunded': issue ? items.last['total'] : 0,
  };
}
