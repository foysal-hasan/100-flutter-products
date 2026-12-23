import 'package:velour/core/core.dart';

String hoursAgo(int hours) =>
    DateTime.now().subtract(Duration(hours: hours)).toIso8601String();

DateTime day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

Json _line(
  String garmentId,
  String name,
  String colour,
  String size,
  num price, {
  bool tailored = false,
}) => {
  'id': '$garmentId-${colour.toLowerCase()}-${size.toLowerCase()}',
  'garmentId': garmentId,
  'name': name,
  'colour': colour,
  'size': size,
  'unitPrice': price,
  'tailored': tailored,
};

Json _order(
  String id,
  int placedHoursAgo,
  List<Json> lines, {
  String kind = 'purchase',
  num discount = 0,
  num shipping = 0,
  List<String> returned = const [],
  int? returnedHoursAgo,
}) => {
  'id': id,
  'kind': kind,
  'placedAt': hoursAgo(placedHoursAgo),
  'lines': lines,
  'discount': discount,
  'shipping': shipping,
  'recipient': 'Alex Morgan',
  'address': '14 Quayside Lane, Norwick NW3 8QT',
  'cancelledAt': null,
  'returned': returned,
  'returnedAt': returnedHoursAgo == null ? null : hoursAgo(returnedHoursAgo),
};

final List<Json> orderSeed = [
  _order('VL-30871', 24 * 7, kind: 'trial', [
    _line('g9', 'Day Dress', 'Cocoa', 'S', 540),
    _line('g17', 'Cable Cardigan', 'Ivory', 'S', 420),
    _line('g6', 'Lido Jacket', 'Olive', 'S', 740),
  ]),
  _order('VL-30812', 30, [
    _line('g16', 'Pencil Skirt', 'Black', 'S', 340),
  ], shipping: 25),
  _order('VL-30544', 24 * 9, [
    _line('g14', 'Ribbed Rollneck', 'Oat', 'S', 290),
    _line('g15', 'Pleated Trousers', 'Charcoal', 'S', 380, tailored: true),
  ], discount: 67),
  _order('VL-29908', 24 * 70, [
    _line('g18', 'Heeled Ankle Boot', 'Black', '39', 560),
    _line('g8', 'Poplin Shirt', 'White', 'S', 260),
  ]),
  _order('VL-29120', 24 * 150, [
    _line('g7', 'Atelier Trench', 'Stone', 'S', 1150, tailored: true),
  ]),
  _order(
    'VL-28411',
    24 * 230,
    kind: 'trial',
    [
      _line('g20', 'Folio Bag', 'Chestnut', 'One size', 890),
      _line('g4', 'Marais Silk Dress', 'Champagne', 'S', 690),
      _line('g3', 'Tuxedo Blazer', 'Ivory', 'S', 980),
    ],
    returned: ['g3-ivory-s'],
    returnedHoursAgo: 24 * 225,
  ),
];

/// Days before today each owned piece was worn.
const _worn = {
  'g14|Oat': [1, 4],
  'g15|Charcoal': [1, 3, 5],
  'g18|Black': [1, 3, 4, 8, 11, 13, 17, 20, 24, 29, 33, 40, 46, 52],
  'g8|White': [3, 8, 13, 20, 29, 41, 55],
  'g7|Stone': [3, 8, 11, 17, 24, 33, 47, 60, 72, 88, 101],
  'g20|Chestnut': [1, 3, 5, 8, 11, 17, 24, 29, 40, 52, 66, 79, 95, 120, 144],
  'g4|Champagne': [98, 131, 170],
};

final List<Json> wearSeed = [
  for (final MapEntry(key: item, value: days) in _worn.entries)
    for (final offset in days)
      {
        'id': 'w-$item-$offset',
        'itemId': item,
        'day': day(-offset).toIso8601String(),
      },
];

Json _look(
  String id,
  String name,
  String occasion,
  Map<String, (String, String)> pieces, [
  String note = '',
]) => {
  'id': id,
  'name': name,
  'occasion': occasion,
  'note': note,
  'pieces': {
    for (final MapEntry(:key, :value) in pieces.entries)
      key: {'garmentId': value.$1, 'colour': value.$2},
  },
};

final List<Json> lookSeed = [
  _look('l1', 'Monday, sharp', 'work', {
    'outer': ('g7', 'Stone'),
    'top': ('g14', 'Oat'),
    'bottom': ('g15', 'Charcoal'),
    'shoes': ('g18', 'Black'),
    'bag': ('g20', 'Chestnut'),
  }, 'Sleeves pushed up, belt loose.'),
  _look('l2', 'Opening night', 'evening', {
    'outer': ('g1', 'Ink'),
    'dress': ('g2', 'Garnet'),
    'shoes': ('g19', 'Garnet'),
    'bag': ('g21', 'Gold'),
  }),
  _look('l3', 'Gallery Saturday', 'weekend', {
    'top': ('g8', 'White'),
    'bottom': ('g16', 'Black'),
    'shoes': ('g18', 'Black'),
    'bag': ('g20', 'Chestnut'),
  }, 'Swap the skirt for flannel trousers if it is cold.'),
  _look('l4', 'Garden vows', 'wedding', {
    'dress': ('g4', 'Champagne'),
    'outer': ('g6', 'Sand'),
    'shoes': ('g18', 'Chestnut'),
  }),
];

Json _plan(int offset, String lookId, {bool worn = false}) => {
  'id': Fmt.pattern('yyyy-MM-dd', day(offset)),
  'lookId': lookId,
  'worn': worn,
};

final List<Json> plannedLookSeed = [
  _plan(-1, 'l1', worn: true),
  _plan(0, 'l3'),
  _plan(2, 'l1'),
  _plan(5, 'l2'),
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
    'label': 'Office',
    'recipient': 'Alex Morgan',
    'street': '2 Exchange Square, floor 4',
    'city': 'Norwick',
    'postcode': 'NW1 5AA',
    'isDefault': false,
  },
];
