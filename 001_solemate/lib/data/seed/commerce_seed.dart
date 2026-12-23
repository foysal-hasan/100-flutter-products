import 'package:solemate/core/core.dart';

import 'sneaker_seed.dart';

Json _line(String productId, String name, num price, {int quantity = 1}) => {
  'id': '$productId-42',
  'productId': productId,
  'name': name,
  'size': 42,
  'unitPrice': price,
  'quantity': quantity,
  'dropId': null,
  'reservedUntil': null,
};

Json _order(
  String id,
  int hoursAgo,
  List<Json> lines, {
  num discount = 0,
  num shipping = 0,
  String method = 'standard',
  String? cancelledAt,
  Json? returned,
}) => {
  'id': id,
  'placedAt': fromNow(hours: -hoursAgo),
  'lines': lines,
  'subtotal': lines.fold<num>(
    0,
    (sum, line) => sum + (line['unitPrice'] as num) * (line['quantity'] as num),
  ),
  'discount': discount,
  'shipping': shipping,
  'recipient': 'Alex Morgan',
  'address': '14 Quayside Lane, Norwick NW3 8QT',
  'method': method,
  'cancelledAt': cancelledAt,
  'returned': returned,
};

final List<Json> orderSeed = [
  _order('SM-20418', 30, [_line('s13', 'Fjord Trail Low', 134)], shipping: 9),
  _order(
    'SM-20391',
    3,
    [_line('s8', 'Canvas Daily', 65, quantity: 2)],
    shipping: 19,
    method: 'express',
  ),
  _order('SM-19872', 24 * 12, [
    _line('s1', 'Aero Drift', 139),
    _line('s12', 'Harbor Suede', 135),
  ], discount: 41.1),
  _order('SM-19340', 24 * 34, [_line('s17', 'Pacer 12', 99)], shipping: 9),
  _order(
    'SM-18807',
    24 * 71,
    [_line('s7', 'Baseline Pro', 145)],
    shipping: 9,
    returned: {
      'lineIds': ['s7-42'],
      'reason': 'tooLarge',
      'requestedAt': fromNow(days: -60),
      'refund': 154,
    },
  ),
  _order(
    'SM-18155',
    24 * 96,
    [_line('s11', 'Dunk Theory', 129)],
    shipping: 9,
    cancelledAt: fromNow(hours: -24 * 96 + 2),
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
    'label': 'Studio',
    'recipient': 'Alex Morgan',
    'street': 'Unit 6, Tannery Yard',
    'city': 'Norwick',
    'postcode': 'NW1 2BD',
    'isDefault': false,
  },
];
