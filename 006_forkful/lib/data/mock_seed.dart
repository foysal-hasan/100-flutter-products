import 'package:forkful/core/core.dart';

import '../domain/clock.dart';
import 'order_seed.dart';
import 'restaurant_seed.dart';
import 'review_seed.dart';

final DateTime _now = Clock.now();

final MockSeed mockSeed = {
  'restaurants': restaurantSeed,
  'orders': orderSeed,
  'reviews': reviewSeed,
  'addresses': [
    _address(
      'a1',
      'home',
      'Home',
      '14 Harbour Street',
      'Flat 3',
      'Buzzer 3, then second door on the left',
      true,
    ),
    _address(
      'a2',
      'work',
      'Studio',
      '200 Mercer Row',
      'Floor 4',
      'Leave with reception',
      false,
    ),
    _address('a3', 'other', 'Mum and Dad', '7 Willow Close', '', '', false),
  ],
  'cards': [
    _card('c1', 'Visa', '4242', 4, _now.year + 2, true),
    _card('c2', 'Mastercard', '8210', 11, _now.year + 1, false),
    _card('c3', 'Visa', '0077', 1, _now.year - 1, false),
  ],
  'vouchers': [
    _voucher(
      'v1',
      'HELLO20',
      '20% off, up to \$8',
      'percent',
      20,
      1500,
      21,
      cap: 800,
    ),
    _voucher('v2', 'FREERIDE', 'Free delivery', 'freeDelivery', 0, 1200, 3),
    _voucher(
      'v3',
      'SLICE5',
      '\$5 off any pizza place',
      'fixed',
      500,
      2000,
      12,
      cuisine: 'Pizza',
    ),
    _voucher('v4', 'FEAST12', '\$12 off a big order', 'fixed', 1200, 6000, 30),
    _voucher('v5', 'AUTUMN10', '\$10 off', 'fixed', 1000, 3000, -16),
    _voucher(
      'v6',
      'POINTS80',
      'Free delivery',
      'freeDelivery',
      0,
      0,
      8,
      points: 80,
      usedDaysAgo: 12,
    ),
  ],
};

Json _address(
  String id,
  String kind,
  String label,
  String street,
  String details,
  String instructions,
  bool isDefault,
) => {
  'id': id,
  'kind': kind,
  'label': label,
  'street': street,
  'details': details,
  'instructions': instructions,
  'isDefault': isDefault,
};

Json _card(
  String id,
  String network,
  String last4,
  int month,
  int year,
  bool isDefault,
) => {
  'id': id,
  'network': network,
  'last4': last4,
  'holder': 'Alex Morgan',
  'expiryMonth': month,
  'expiryYear': year,
  'isDefault': isDefault,
};

Json _voucher(
  String id,
  String code,
  String title,
  String kind,
  int value,
  int minSpend,
  int days, {
  int? cap,
  String? cuisine,
  int points = 0,
  int? usedDaysAgo,
}) => {
  'id': id,
  'code': code,
  'title': title,
  'kind': kind,
  'value': value,
  'cap': cap,
  'minSpend': minSpend,
  'cuisine': cuisine,
  'pointsCost': points,
  'expiresAt': _now.add(Duration(days: days)).toIso8601String(),
  'usedAt': usedDaysAgo == null
      ? null
      : _now.subtract(Duration(days: usedDaysAgo)).toIso8601String(),
};
