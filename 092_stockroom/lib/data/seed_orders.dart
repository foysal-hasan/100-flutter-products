import 'package:stockroom/core/core.dart';

import 'mock_seed.dart';
import 'seed_products.dart';

Json _move(
  String id,
  num days,
  String product,
  String type,
  int quantity,
  String reason, {
  String at = 'l1',
  String? to,
  String actor = 'Alex Morgan',
  String reference = '',
}) => {
  'id': id,
  'productId': product,
  'productName': seedName(product),
  'type': type,
  'quantity': quantity,
  'reason': reason,
  'date': seedDate(days),
  'locationId': at,
  'toLocationId': to,
  'actor': actor,
  'reference': reference,
};

const _staff = ['Alex Morgan', 'Priti Shah', 'Colm Reilly'];

/// Regular sales of the last six weeks: product, units and days between sales.
const _sales = [
  ('p1', 60, 2),
  ('p2', 90, 3),
  ('p4', 1, 4),
  ('p6', 9, 3),
  ('p8', 6, 5),
  ('p10', 2, 3),
  ('p13', 120, 6),
  ('p18', 3, 4),
  ('p11', 2, 5),
  ('p21', 3, 5),
  ('p7', 1, 7),
  ('p22', 6, 6),
];

final List<Json> seedMovements = [
  _move('m1', 0.05, 'p1', 'stockOut', 60, 'Sale', at: 'l2'),
  _move(
    'm2',
    0.1,
    'p6',
    'transfer',
    20,
    'Restock',
    to: 'l2',
    actor: 'Priti Shah',
  ),
  _move(
    'm3',
    0.2,
    'p8',
    'stockOut',
    4,
    'Used on job',
    at: 'l3',
    actor: 'Colm Reilly',
  ),
  _move(
    'm4',
    1.1,
    'p11',
    'stockIn',
    20,
    'Delivery',
    reference: 'PO-1041',
    actor: 'Priti Shah',
  ),
  _move(
    'm5',
    1.2,
    'p23',
    'stockIn',
    8,
    'Delivery',
    reference: 'PO-1041',
    actor: 'Priti Shah',
  ),
  _move('m6', 1.4, 'p10', 'stockOut', 2, 'Damaged'),
  _move('m7', 2.2, 'p3', 'stockIn', 1, 'Customer return', at: 'l2'),
  _move(
    'm8',
    3.1,
    'p19',
    'transfer',
    6,
    'Job site',
    to: 'l3',
    actor: 'Colm Reilly',
  ),
  _move('m9', 5.3, 'p5', 'stockOut', 6, 'Sale', at: 'l2'),
  _move('m10', 6.2, 'p9', 'adjustment', -2, 'Count', reference: 'SC-1011'),
  _move('m11', 6.2, 'p20', 'adjustment', 1, 'Count', reference: 'SC-1011'),
  _move(
    'm12',
    9.4,
    'p1',
    'stockIn',
    600,
    'Delivery',
    reference: 'PO-1038',
    actor: 'Priti Shah',
  ),
  _move(
    'm13',
    9.4,
    'p15',
    'stockIn',
    1000,
    'Delivery',
    reference: 'PO-1038',
    actor: 'Priti Shah',
  ),
  _move('m14', 12.5, 'p12', 'stockOut', 4, 'Sale', at: 'l2'),
  _move('m15', 14.1, 'p16', 'stockOut', 2, 'Sale', at: 'l2'),
  _move(
    'm16',
    18.3,
    'p17',
    'stockOut',
    1,
    'Used on job',
    at: 'l3',
    actor: 'Colm Reilly',
  ),
  for (final (i, (product, units, every)) in _sales.indexed)
    for (var day = every + i % 3; day < 42; day += every)
      _move(
        's$i-$day',
        day + 0.3 + i / 40,
        product,
        'stockOut',
        units + (day * 7 + i) % (units ~/ 3 + 1),
        'Sale',
        at: day.isEven ? 'l1' : 'l2',
        actor: _staff[(day + i) % 3],
      ),
];

Json _supplier(String id, String name, String contact, int lead, int minimum) =>
    {
      'id': id,
      'name': name,
      'contact': contact,
      'email': '${contact.split(' ').first.toLowerCase()}@example.com',
      'phone': '+1 555 02${id.substring(1).padLeft(2, '0')}',
      'leadDays': lead,
      'minimumOrder': minimum,
    };

final List<Json> seedSuppliers = [
  _supplier('s1', 'Boltwright Supply', 'Greta Holm', 4, 75),
  _supplier('s2', 'Ferro Tool Works', 'Dario Pinto', 9, 250),
  _supplier('s3', 'Lumen Electrical', 'Aisha Karim', 5, 100),
  _supplier('s4', 'Shieldline Safety', 'Tom Ashdown', 6, 80),
  _supplier('s5', 'Harbour Coatings', 'Mei Lin', 7, 150),
];

Json _order(
  String number,
  String supplier,
  String status,
  Map<String, (int, int)> lines, {
  required num created,
  required num expected,
}) => {
  'id': 'o$number',
  'number': 'PO-$number',
  'supplierId': supplier,
  'locationId': 'l1',
  'status': status,
  'createdAt': seedDate(created),
  'expected': seedDate(expected),
  'lines': [
    for (final MapEntry(:key, value: (ordered, received)) in lines.entries)
      {
        'productId': key,
        'name': seedName(key),
        'ordered': ordered,
        'received': received,
        'unitCost': seedProducts.firstWhere((p) => p['id'] == key)['cost'],
      },
  ],
};

final List<Json> seedOrders = [
  _order(
    '1045',
    's4',
    'draft',
    {'p10': (30, 0), 'p20': (10, 0)},
    created: 0.4,
    expected: -6,
  ),
  _order(
    '1044',
    's2',
    'ordered',
    {'p4': (12, 0), 'p17': (4, 0)},
    created: 3,
    expected: -5,
  ),
  _order(
    '1043',
    's3',
    'partial',
    {'p8': (60, 0), 'p19': (40, 40), 'p6': (60, 40)},
    created: 8,
    expected: -1,
  ),
  _order(
    '1042',
    's1',
    'ordered',
    {'p2': (800, 0), 'p14': (40, 0)},
    created: 9,
    expected: 3,
  ),
  _order(
    '1041',
    's5',
    'received',
    {'p11': (20, 20), 'p23': (8, 8)},
    created: 9,
    expected: 1,
  ),
  _order('1040', 's4', 'received', {'p9': (40, 40)}, created: 21, expected: 14),
  _order('1039', 's2', 'cancelled', {'p16': (8, 0)}, created: 24, expected: 15),
  _order(
    '1038',
    's1',
    'received',
    {'p1': (600, 600), 'p15': (1000, 1000)},
    created: 14,
    expected: 9,
  ),
];
