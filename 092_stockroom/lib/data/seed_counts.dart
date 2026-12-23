import 'package:stockroom/core/core.dart';

import 'mock_seed.dart';
import 'seed_products.dart';

Json _count(
  String number,
  String location,
  String status,
  String by,
  num days,
  Map<String, (int, int?)> lines,
) => {
  'id': 'c$number',
  'number': 'SC-$number',
  'locationId': location,
  'status': status,
  'countedBy': by,
  'startedAt': seedDate(days),
  'lines': [
    for (final MapEntry(:key, value: (expected, counted)) in lines.entries)
      {
        'productId': key,
        'name': seedName(key),
        'bin': seedProducts.firstWhere((p) => p['id'] == key)['bin'],
        'expected': expected,
        'counted': counted,
      },
  ],
};

final List<Json> seedCounts = [
  _count('1014', 'l1', 'counting', 'Alex Morgan', 0.2, {
    'p3': (22, 22),
    'p5': (38, 36),
    'p4': (3, null),
    'p16': (17, null),
    'p17': (9, null),
    'p24': (40, null),
  }),
  _count('1013', 'l2', 'review', 'Priti Shah', 1.3, {
    'p6': (40, 38),
    'p7': (2, 2),
    'p18': (6, 7),
    'p19': (22, 22),
  }),
  _count('1012', 'l3', 'posted', 'Colm Reilly', 4, {
    'p18': (4, 4),
    'p19': (6, 6),
    'p7': (2, 2),
  }),
  _count('1011', 'l1', 'posted', 'Alex Morgan', 6.2, {
    'p9': (57, 55),
    'p10': (9, 9),
    'p20': (20, 21),
    'p21': (12, 12),
  }),
];

Json _audit(num days, String area, String actor, String summary) => {
  'id': 'h$days$area',
  'area': area,
  'actor': actor,
  'summary': summary,
  'at': seedDate(days),
};

final List<Json> seedAudit = [
  _audit(0.2, 'Counts', 'Alex Morgan', 'Started SC-1014 in Main warehouse'),
  _audit(0.4, 'Orders', 'Alex Morgan', 'Drafted PO-1045 for Shieldline Safety'),
  _audit(1.1, 'Orders', 'Priti Shah', 'Received 28 units on PO-1041'),
  _audit(1.3, 'Counts', 'Priti Shah', 'Submitted SC-1013 for review'),
  _audit(2, 'Orders', 'Priti Shah', 'Received 80 units on PO-1043'),
  _audit(3, 'Orders', 'Nora Whitfield', 'Placed PO-1044 with Ferro Tool Works'),
  _audit(4, 'Counts', 'Nora Whitfield', 'Posted SC-1012 without differences'),
  _audit(5, 'Items', 'Nora Whitfield', 'Changed the price of Hole saw kit'),
  _audit(6.2, 'Counts', 'Nora Whitfield', 'Posted SC-1011 with 2 corrections'),
  _audit(
    9,
    'Orders',
    'Nora Whitfield',
    'Placed PO-1042 with Boltwright Supply',
  ),
  _audit(11, 'Items', 'Nora Whitfield', 'Added Wood varnish 2.5 L'),
  _audit(15, 'Orders', 'Nora Whitfield', 'Cancelled PO-1039'),
];
