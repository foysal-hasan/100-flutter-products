import 'package:gadgetry/core/core.dart';

import 'gadget_seed.dart';

final List<Json> priceAlertSeed = [
  {'id': 'd7', 'target': 299, 'createdAt': daysAgo(18)},
  {'id': 'd1', 'target': 750, 'createdAt': daysAgo(25)},
  {'id': 'd12', 'target': 999, 'createdAt': daysAgo(40)},
];

final List<Json> tradeModelSeed = [
  for (final (id, name, kind, value) in const [
    ('t1', 'Pixelon 8', 'phone', 320),
    ('t2', 'Pixelon 7', 'phone', 190),
    ('t3', 'Lumo One', 'phone', 110),
    ('t4', 'Nova Fold (first edition)', 'fold', 480),
    ('t5', 'AeroBook 13', 'laptop', 540),
    ('t6', 'Slate Go 12', 'laptop', 210),
    ('t7', 'Tempo Watch', 'watch', 90),
    ('t8', 'Hush (first edition)', 'headphones', 85),
    ('t9', 'Vista M30', 'camera', 420),
  ])
    {'id': id, 'name': name, 'kind': kind, 'topValue': value},
];

final List<Json> tradeInSeed = [
  {
    'id': 'ti1',
    'modelId': 't1',
    'name': 'Pixelon 8',
    'kind': 'phone',
    'condition': 'good',
    'value': 255,
    'createdAt': daysAgo(11),
    'orderId': null,
  },
  {
    'id': 'ti2',
    'modelId': 't6',
    'name': 'Slate Go 12',
    'kind': 'laptop',
    'condition': 'worn',
    'value': 115,
    'createdAt': daysAgo(18),
    'orderId': 'GX-54870',
  },
  {
    'id': 'ti3',
    'modelId': 't7',
    'name': 'Tempo Watch',
    'kind': 'watch',
    'condition': 'worn',
    'value': 45,
    'createdAt': daysAgo(70),
    'orderId': null,
  },
];

Json _line(
  String gadgetId,
  String name,
  num price, {
  String variant = '',
  bool shield = false,
}) => {
  'id': '$gadgetId-${variant.isEmpty ? 'standard' : variant}',
  'gadgetId': gadgetId,
  'name': name,
  'variant': variant,
  'unitPrice': price,
  'quantity': 1,
  'shield': shield,
};

Json _order(
  String id,
  num age,
  List<Json> lines, {
  num discount = 0,
  num shipping = 0,
  num credit = 0,
  int months = 1,
  String? tradeInId,
}) => {
  'id': id,
  'placedAt': daysAgo(age),
  'lines': lines,
  'discount': discount,
  'shipping': shipping,
  'credit': credit,
  'recipient': 'Alex Morgan',
  'address': '14 Quayside Lane, Norwick NW3 8QT',
  'months': months,
  'tradeInId': tradeInId,
  'cancelledAt': null,
  'returned': <String>[],
  'priceMatches': <String, num>{},
};

final List<Json> orderSeed = [
  _order('GX-55021', 1, [_line('d8', 'Pebble Buds', 129)], shipping: 12),
  _order(
    'GX-54870',
    16,
    [
      _line('d4', 'AeroBook 14', 1299, variant: '16 GB, 512 GB', shield: true),
      _line('x3', 'Dock 7 Hub', 79),
    ],
    months: 12,
    credit: 115,
    tradeInId: 'ti2',
  ),
  _order('GX-51344', 210, [
    _line('d10', 'Tempo Watch S', 319, variant: '41 mm'),
  ]),
  _order('GX-47702', 700, [_line('d9', 'Boulder Speaker', 199)], shipping: 12),
];

final List<Json> deviceSeed = [
  {
    'id': 'dev1',
    'name': 'Pixelon 8',
    'kind': 'phone',
    'serial': 'PX8K22M4419',
    'purchasedAt': daysAgo(820),
    'price': 749,
  },
  {
    'id': 'dev2',
    'name': 'Vista M30',
    'kind': 'camera',
    'serial': 'VM30A771203',
    'purchasedAt': daysAgo(430),
    'price': 899,
  },
];

final List<Json> claimSeed = [
  {
    'id': 'RP-2217',
    'deviceId': 'GX-51344/d10-41 mm/0',
    'deviceName': 'Tempo Watch S',
    'issue': 'battery',
    'description': 'Lasts a day and a half instead of six, even without GPS.',
    'handover': 'courier',
    'cost': 0,
    'filedAt': daysAgo(2.4),
    'withdrawnAt': null,
  },
  {
    'id': 'RP-1980',
    'deviceId': 'dev1',
    'deviceName': 'Pixelon 8',
    'issue': 'crackedScreen',
    'description': 'Dropped on tiles, lower left corner.',
    'handover': 'store',
    'cost': 187,
    'filedAt': daysAgo(300),
    'withdrawnAt': null,
  },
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
    'label': 'Work',
    'recipient': 'Alex Morgan',
    'street': '2 Exchange Square, reception',
    'city': 'Norwick',
    'postcode': 'NW1 5AA',
    'isDefault': false,
  },
];
