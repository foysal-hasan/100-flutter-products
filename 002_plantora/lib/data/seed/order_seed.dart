import 'package:plantora/core/core.dart';

import '../../domain/store_policy.dart';
import 'garden_seed.dart';

/// The greenhouse delivers from Tuesday to Friday; moves other days back.
String _pastDelivery(int daysBack) {
  final now = DateTime.now();
  var day = DateTime(now.year, now.month, now.day - daysBack);
  while (day.weekday < DateTime.tuesday || day.weekday > DateTime.friday) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return day.toIso8601String();
}

Json _line(
  String productId,
  String name,
  num price, {
  String variant = 'Small pot, 12 cm',
  String size = 'small',
  int? potCm = 12,
  int quantity = 1,
}) => {
  'id': '$productId-$size',
  'productId': productId,
  'name': name,
  'variant': variant,
  'unitPrice': price,
  'isPlant': potCm != null,
  'potCm': potCm,
  'quantity': quantity,
};

Json _order(
  String id, {
  required int placed,
  required int? delivered,
  required List<Json> lines,
  num discount = 0,
  num shipping = 0,
  List<Json> claims = const [],
  List<String> planted = const [],
  String? cancelledAt,
}) => {
  'id': id,
  'placedAt': daysAgo(placed, hour: 10),
  'deliveryDay': delivered == null
      ? deliveryDays(DateTime.now())[1].toIso8601String()
      : _pastDelivery(delivered),
  'lines': lines,
  'subtotal': lines.fold<num>(
    0,
    (sum, line) => sum + (line['unitPrice'] as num) * (line['quantity'] as num),
  ),
  'discount': discount,
  'shipping': shipping,
  'recipient': 'Alex Morgan',
  'address': '14 Quayside Lane, Norwick NW3 8QT',
  'cancelledAt': cancelledAt,
  'claims': claims,
  'planted': planted,
};

final List<Json> orderSeed = [
  _order(
    'PL-10412',
    placed: 1,
    delivered: null,
    shipping: 7.5,
    lines: [
      _line('pl16', 'Cast Iron Plant', 34),
      _line(
        'su1',
        'Airy Potting Mix',
        11.5,
        variant: '10 l',
        size: 'item',
        potCm: null,
        quantity: 2,
      ),
    ],
  ),
  _order(
    'PL-10377',
    placed: 16,
    delivered: 10,
    discount: 4.5,
    shipping: 7.5,
    lines: [
      _line('pl13', 'String of Hearts', 21),
      _line('pl10', 'Zebra Haworthia', 14),
      _line(
        'su6',
        'Brass Mister',
        24,
        variant: '300 ml',
        size: 'item',
        potCm: null,
      ),
    ],
  ),
  _order(
    'PL-10102',
    placed: 78,
    delivered: 75,
    shipping: 7.5,
    lines: [
      _line(
        'pl9',
        'Peace Lily',
        39,
        variant: 'Medium pot, 17 cm',
        size: 'medium',
        potCm: 17,
      ),
    ],
    planted: ['pl9-medium'],
  ),
  _order(
    'PL-09954',
    placed: 99,
    delivered: 95,
    shipping: 7.5,
    lines: [
      _line('pl6', 'Calathea Orbit', 42),
      _line('pl12', 'Maidenhair Fern', 22),
    ],
    claims: [
      {
        'lineId': 'pl12-small',
        'problem': 'cold',
        'resolution': 'refund',
        'at': daysAgo(94),
        'note': 'Black fronds after a frosty night in the van.',
      },
    ],
    planted: ['pl6-small'],
  ),
];

final List<Json> addressSeed = [
  {
    'id': 'a1',
    'label': 'Home',
    'recipient': 'Alex Morgan',
    'street': '14 Quayside Lane',
    'city': 'Norwick',
    'postcode': 'NW3 8QT',
    'isDefault': true,
  },
  {
    'id': 'a2',
    'label': 'Mum',
    'recipient': 'Helen Morgan',
    'street': '3 Orchard Close',
    'city': 'Elmsby',
    'postcode': 'EL2 4RA',
    'isDefault': false,
  },
];
