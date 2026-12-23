import 'package:brewhouse/core/core.dart';

import '../domain/clock.dart';
import '../domain/drink_config.dart';
import '../domain/menu_item.dart';
import '../domain/pickup_order.dart';
import 'catalog_seed.dart';
import 'menu_mappers.dart';

final DateTime _now = Clock.now();

DateTime _day(int offset) => DateTime(_now.year, _now.month, _now.day + offset);

/// Days ago, hour, minute, store index, items with quantity, flags.
/// Flags: w paid by card, p pass used, r reward used, c cancelled.
const List<(int, int, int, int, List<(String, int)>, String)> _history = [
  (0, 7, 32, 0, [('filter', 1), ('croissant', 1)], 'wp'),
  (1, 14, 5, 1, [('cortado', 1), ('cookie', 1)], 'w'),
  (1, 8, 12, 0, [('flat', 1)], 'w'),
  (2, 8, 20, 0, [('batch', 1)], 'wp'),
  (3, 10, 40, 4, [('cardamom', 2), ('bun', 2)], ''),
  (5, 8, 8, 0, [('flat', 1)], 'w'),
  (6, 8, 15, 3, [('coldbrew', 1)], 'w'),
  (7, 7, 58, 0, [('filter', 1)], 'wp'),
  (9, 9, 30, 2, [('matcha', 1), ('banana', 1)], 'w'),
  (10, 8, 11, 0, [('mocha', 1)], 'wc'),
  (12, 11, 2, 1, [('flat', 2), ('toastie', 1)], 'wr'),
  (14, 8, 25, 0, [('batch', 1)], 'wp'),
  (16, 8, 17, 0, [('maple', 1)], 'w'),
  (19, 15, 44, 2, [('chai', 1), ('cookie', 1)], ''),
  (22, 8, 5, 0, [('flat', 3), ('croissant', 2)], 'w'),
  (27, 9, 50, 4, [('tonic', 2)], 'w'),
  (33, 8, 14, 0, [('cortado', 2)], 'w'),
];

final List<Json> orderSeed = [
  _order(
    id: 'live',
    code: 'B-318',
    placedAt: _now.subtract(const Duration(minutes: 4)),
    store: 0,
    items: const [('flat', 1), ('cardamom', 1)],
    flags: 'w',
    wait: 7,
    isLive: true,
  ),
  for (final (i, (days, hour, minute, store, items, flags)) in _history.indexed)
    if (_day(-days).add(Duration(hours: hour, minutes: minute)).isBefore(_now))
      _order(
        id: 'o$i',
        code: 'B-${311 - i * 9}',
        placedAt: _day(-days).add(Duration(hours: hour, minutes: minute)),
        store: store,
        items: items,
        flags: flags,
        wait: 8,
      ),
];

MenuItem _menuItem(String id) =>
    menuFromJson(menuSeed.firstWhere((m) => m['id'] == id));

Json _order({
  required String id,
  required String code,
  required DateTime placedAt,
  required int store,
  required List<(String, int)> items,
  required String flags,
  required int wait,
  bool isLive = false,
}) {
  final lines = [
    for (final (itemId, quantity) in items)
      BagLine(
        item: _menuItem(itemId),
        quantity: quantity,
        config: DrinkConfig(milk: itemId == 'mocha' ? Milk.whole : Milk.oat),
      ),
  ];
  final best = lines
      .where((l) => l.item.isDrink)
      .fold(0, (max, l) => l.unitPrice > max ? l.unitPrice : max);
  final pickupAt = placedAt.add(Duration(minutes: wait));
  return {
    'id': id,
    'code': code,
    'lines': [
      for (final l in lines)
        {
          'itemId': l.item.id,
          'name': l.item.name,
          'summary': l.summary,
          'isDrink': l.item.isDrink,
          'config': configToJson(l.config),
          'quantity': l.quantity,
          'total': l.total,
          'caffeine': l.caffeine,
        },
    ],
    'subtotal': lines.subtotal,
    'rewardDiscount': flags.contains('r') ? best : 0,
    'passDiscount': flags.contains('p') ? best : 0,
    'payment': flags.contains('w')
        ? PaymentMethod.wallet.name
        : PaymentMethod.counter.name,
    'storeId': storeSeed[store]['id'],
    'storeName': storeSeed[store]['name'],
    'placedAt': placedAt.toIso8601String(),
    'pickupAt': pickupAt.toIso8601String(),
    'prepMinutes': wait - 1,
    'collectedAt': isLive || flags.contains('c')
        ? null
        : pickupAt.add(const Duration(minutes: 3)).toIso8601String(),
    'cancelledAt': flags.contains('c')
        ? placedAt.add(const Duration(seconds: 40)).toIso8601String()
        : null,
  };
}
