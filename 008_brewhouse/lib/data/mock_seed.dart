import 'package:brewhouse/core/core.dart';

import '../domain/clock.dart';
import '../domain/coffee_pass.dart';
import '../domain/drink_config.dart';
import '../domain/pickup_order.dart';
import 'catalog_seed.dart';
import 'menu_mappers.dart';
import 'order_seed.dart';

final DateTime _now = Clock.now();

final MockSeed mockSeed = {
  'menu': menuSeed,
  'stores': storeSeed,
  'orders': orderSeed,
  'wallet': _wallet,
  'usuals': [
    _usual(
      'u1',
      'Monday armour',
      'flat',
      const DrinkConfig(size: CupSize.large, milk: Milk.oat, extraShots: 1),
    ),
    _usual(
      'u2',
      'After lunch',
      'cortado',
      const DrinkConfig(size: CupSize.small, decaf: true),
    ),
    _usual(
      'u3',
      'Sunday walk',
      'maple',
      const DrinkConfig(milk: Milk.oat, syrup: Syrup.hazelnut),
    ),
  ],
  'gifts': [
    _gift(
      'g1',
      'PLUM-7K2M',
      1000,
      'Noor Haddad',
      'For the lift to the airport. Get the big one.',
      2,
      incoming: true,
    ),
    _gift(
      'g2',
      'BEAN-4XRT',
      500,
      'Jonas Weller',
      'Happy exam week',
      21,
      incoming: false,
      redeemedAfter: 1,
    ),
    _gift(
      'g3',
      'MINT-9QPA',
      2000,
      'Priya Nair',
      'Welcome to the neighbourhood',
      48,
      incoming: true,
      redeemedAfter: 2,
    ),
  ],
  'passes': [
    {
      'id': 'p1',
      'plan': PassPlan.filter.name,
      'startsAt': _day(-26).toIso8601String(),
    },
  ],
};

DateTime _day(int offset) => DateTime(_now.year, _now.month, _now.day + offset);

Json _usual(String id, String name, String item, DrinkConfig config) => {
  'id': id,
  'name': name,
  'itemId': item,
  'config': configToJson(config),
};

Json _gift(
  String id,
  String code,
  int amount,
  String person,
  String message,
  int daysAgo, {
  required bool incoming,
  int? redeemedAfter,
}) {
  final created = _day(-daysAgo).add(const Duration(hours: 9));
  return {
    'id': id,
    'code': code,
    'amount': amount,
    'person': person,
    'message': message,
    'createdAt': created.toIso8601String(),
    'isIncoming': incoming,
    'redeemedAt': redeemedAfter == null
        ? null
        : created.add(Duration(days: redeemedAfter)).toIso8601String(),
  };
}

final List<Json> _wallet = [
  _entry(
    't1',
    'topUp',
    5000,
    _day(-34).add(const Duration(hours: 8)),
    'Visa ending 4242',
  ),
  _entry(
    't2',
    'bonus',
    300,
    _day(-34).add(const Duration(hours: 8)),
    'For adding \$50',
  ),
  _entry(
    't3',
    'giftReceived',
    2000,
    _day(-46).add(const Duration(hours: 9)),
    'From Priya Nair',
  ),
  _entry(
    't4',
    'pass',
    -PassPlan.filter.price,
    _day(-26).add(const Duration(hours: 7)),
    PassPlan.filter.title,
  ),
  _entry(
    't5',
    'giftSent',
    -500,
    _day(-21).add(const Duration(hours: 9)),
    'To Jonas Weller',
  ),
  _entry(
    't7',
    'topUp',
    5000,
    _day(-20).add(const Duration(hours: 12)),
    'Visa ending 4242',
  ),
  _entry(
    't8',
    'bonus',
    300,
    _day(-20).add(const Duration(hours: 12)),
    'For adding \$50',
  ),
  _entry(
    't6',
    'topUp',
    2500,
    _day(-8).add(const Duration(hours: 18)),
    'Visa ending 4242',
  ),
  for (final o in orderSeed)
    if (o['payment'] == PaymentMethod.wallet.name) ...[
      if (_paid(o) > 0)
        _entry(
          'w${o['id']}',
          'purchase',
          -_paid(o),
          DateTime.parse(o['placedAt'] as String),
          '${o['storeName']}',
          order: o['id'] as String,
        ),
      if (o['cancelledAt'] != null)
        _entry(
          'r${o['id']}',
          'refund',
          _paid(o),
          DateTime.parse(o['cancelledAt'] as String),
          '${o['storeName']}',
          order: o['id'] as String,
        ),
    ],
];

int _paid(Json o) =>
    (o['subtotal'] as int) -
    (o['rewardDiscount'] as int) -
    (o['passDiscount'] as int);

Json _entry(
  String id,
  String kind,
  int amount,
  DateTime at,
  String detail, {
  String? order,
}) => {
  'id': id,
  'kind': kind,
  'amount': amount,
  'at': at.toIso8601String(),
  'detail': detail,
  'orderId': order,
};
