import 'package:nestling/core/core.dart';

DateTime day(int offset, [int hour = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, hour);
}

/// The same day, or the Monday after a Sunday: no vans on Sundays.
DateTime _workday(int offset) {
  final date = day(offset);
  return date.weekday == DateTime.sunday
      ? DateTime(date.year, date.month, date.day + 1)
      : date;
}

Json _placed(
  String furnitureId,
  String finish,
  num x,
  num y, [
  int turns = 0,
]) => {
  'id': '$furnitureId-$x-$y',
  'furnitureId': furnitureId,
  'finish': finish,
  'x': x,
  'y': y,
  'quarterTurns': turns,
};

final List<Json> roomPlanSeed = [
  {
    'id': 'r1',
    'name': 'Living room',
    'widthCm': 460,
    'depthCm': 380,
    'budget': 3800,
    'door': {'wall': 'bottom', 'offsetCm': 350, 'widthCm': 85},
    'window': {'wall': 'top', 'offsetCm': 120, 'widthCm': 200},
    'placements': [
      _placed('f14', 'Oatmeal', 220, 185),
      _placed('f1', 'Moss', 220, 46),
      _placed('f2', 'Oak', 220, 165),
      _placed('f4', 'Ochre', 45, 235, 3),
      _placed('f15', 'Oak', 90, 359, 2),
      _placed('f3', 'Brass', 395, 25),
    ],
  },
  {
    'id': 'r2',
    'name': 'Bedroom',
    'widthCm': 360,
    'depthCm': 330,
    'budget': 2800,
    'door': {'wall': 'left', 'offsetCm': 230, 'widthCm': 80},
    'window': {'wall': 'right', 'offsetCm': 90, 'widthCm': 140},
    'placements': [
      _placed('f5', 'Oak', 180, 105),
      _placed('f6', 'Oak', 70, 20),
      _placed('f6', 'Oak', 290, 20),
      _placed('f7', 'White', 270, 300, 2),
    ],
  },
  {
    'id': 'r3',
    'name': 'Study corner',
    'widthCm': 260,
    'depthCm': 240,
    'budget': 900,
    'door': {'wall': 'bottom', 'offsetCm': 10, 'widthCm': 80},
    'window': {'wall': 'top', 'offsetCm': 60, 'widthCm': 120},
    'placements': [_placed('f12', 'Oak', 242, 130, 1)],
  },
];

/// Some windows fill up first; the pattern keeps every week bookable.
final List<Json> deliveryCalendarSeed = [
  for (var i = 1; i < 90; i++)
    {
      'id': Fmt.pattern('yyyy-MM-dd', day(i)),
      'full': {
        if (i % 3 == 0) 'morning',
        if (i % 4 == 1) 'midday',
        if (i % 5 == 0) ...['midday', 'evening'],
        if (i % 11 == 6) ...['morning', 'midday', 'evening'],
      }.toList(),
    },
];

Json _line(
  String furnitureId,
  String name,
  String finish,
  num price, {
  int kg = 20,
  int minutes = 30,
  int leadDays = 0,
  int quantity = 1,
}) => {
  'id': '$furnitureId-${finish.toLowerCase()}',
  'furnitureId': furnitureId,
  'name': name,
  'finish': finish,
  'unitPrice': price,
  'weightKg': kg,
  'assemblyMinutes': minutes,
  'leadDays': leadDays,
  'quantity': quantity,
};

Json _order(
  String id, {
  required int placed,
  required int delivery,
  required String window,
  required String level,
  required List<Json> lines,
  num discount = 0,
  num shipping = 0,
  num service = 0,
}) => {
  'id': id,
  'placedAt': day(placed, 11).toIso8601String(),
  'lines': lines,
  'discount': discount,
  'shipping': shipping,
  'service': service,
  'level': level,
  'deliveryDay': _workday(delivery).toIso8601String(),
  'window': window,
  'recipient': 'Alex Morgan',
  'address': '14 Quayside Lane, Norwick NW3 8QT',
  'cancelledAt': null,
  'returned': <String>[],
};

final List<Json> orderSeed = [
  _order(
    'NS-41190',
    placed: -9,
    delivery: 6,
    window: 'midday',
    level: 'assembly',
    service: 67,
    lines: [
      _line(
        'f13',
        'Hollis Loveseat',
        'Moss',
        940,
        kg: 51,
        minutes: 35,
        leadDays: 14,
      ),
    ],
  ),
  _order(
    'NS-40733',
    placed: -12,
    delivery: -5,
    window: 'morning',
    level: 'room',
    service: 39,
    shipping: 49,
    lines: [
      _line('f12', 'Ladder Bookcase', 'Oak', 320, kg: 27, minutes: 55),
      _line('f6', 'Tuck Nightstand', 'Oak', 160, kg: 11, minutes: 0),
    ],
  ),
  _order(
    'NS-37206',
    placed: -140,
    delivery: -131,
    window: 'evening',
    level: 'doorstep',
    discount: 64,
    lines: [
      _line('f17', 'Orchard Round Table', 'Walnut', 640, kg: 38, minutes: 25),
    ],
  ),
];

final List<Json> sampleBoxSeed = [
  {
    'id': 'sb1',
    'swatches': ['Linen/Moss', 'Linen/Clay', 'Wool/Ochre'],
    'orderedAt': day(-14, 9).toIso8601String(),
    'address': '14 Quayside Lane, Norwick NW3 8QT',
  },
];

final List<Json> partRequestSeed = [
  {
    'id': 'pr1',
    'itemId': 'NS-40733_f12-oak',
    'code': 'A2',
    'name': 'Wall anchor',
    'quantity': 1,
    'requestedAt': day(-4, 9).toIso8601String(),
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
    'label': 'Cottage',
    'recipient': 'Alex Morgan',
    'street': '3 Orchard Close',
    'city': 'Elmsby',
    'postcode': 'EL2 4RA',
    'isDefault': false,
  },
];
