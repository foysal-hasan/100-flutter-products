import 'package:posly/core/core.dart';

import 'mock_seed.dart';
import 'seed_menu.dart';

const _staff = ['Alex Morgan', 'Mira Solis', 'Jonas Wirth'];

DateTime _midnight(int daysAgo) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo);
}

/// Opening of today's shift: this morning, or a few hours ago at night.
DateTime _openedToday() {
  final now = DateTime.now();
  final morning = _midnight(0).add(const Duration(hours: 7, minutes: 30));
  final recent = now.subtract(const Duration(hours: 5));
  if (now.isAfter(morning.add(const Duration(hours: 1)))) return morning;
  return recent.isBefore(_midnight(0)) ? _midnight(0) : recent;
}

Json _line(int menuIndex, int quantity, {bool large = false}) {
  final (id, name, _, price, groups, _) = seedMenu[menuIndex % 15];
  return {
    'itemId': id,
    'name': name,
    'priceCents': price,
    'quantity': quantity,
    'note': '',
    'options': [
      if (groups.contains('g1'))
        large
            ? {'name': 'Large', 'priceCents': 70}
            : {'name': 'Regular', 'priceCents': 0},
      if (groups.contains('g2') && menuIndex.isEven)
        {'name': 'Oat milk', 'priceCents': 50},
    ],
  };
}

int _total(List<Json> lines, int discount) {
  final subtotal = lines.fold<int>(0, (sum, l) {
    final options = (l['options'] as List<Json>).fold<int>(
      0,
      (s, o) => s + (o['priceCents'] as int),
    );
    return sum + ((l['priceCents'] as int) + options) * (l['quantity'] as int);
  });
  final net = subtotal - (subtotal * discount / 100).round();
  return net + (net * 8 / 100).round();
}

Json _sale({
  required int day,
  required int index,
  required int number,
  required DateTime at,
}) {
  final seed = day * 13 + index * 7;
  final lines = [
    _line(seed, 1 + seed % 2, large: seed % 3 == 0),
    if (index % 3 != 1) _line(seed + 9, 1),
    if (index % 5 == 0) _line(seed + 4, 2),
  ];
  final discount = index % 9 == 4 ? 10 : 0;
  final total = _total(lines, discount);
  final isCash = seed % 5 < 2;
  return {
    'id': 's$day-$index',
    'number': number,
    'ticket': {
      'lines': lines,
      'discountPercent': discount,
      'taxPercent': 8,
      'customerId': index % 3 == 0 ? 'c${1 + seed % 10}' : null,
      'hasReward': false,
      'name': '',
    },
    'payments': [
      {
        'method': isCash ? 'cash' : 'card',
        'cents': total,
        'tenderedCents': isCash ? (total / 500).ceil() * 500 : total,
        'tipCents': isCash || index.isOdd ? 0 : (total * 0.1).round(),
      },
    ],
    'date': at.toIso8601String(),
    'staff': _staff[(day + index) % 3],
    'shiftId': 'k$day',
    'refunds': const <Json>[],
  };
}

/// Forty days of trade with busy mornings and lunches.
List<Json> seedSales() {
  const minutes = [12, 38, 55, 74, 96, 130, 188, 245, 262, 281, 305, 390, 455];
  final result = <Json>[];
  var number = 1001;
  for (var day = 40; day >= 1; day--) {
    final count = 7 + (day * 5) % 6;
    final open = _midnight(day).add(const Duration(hours: 7, minutes: 30));
    for (var i = 0; i < count; i++) {
      result.add(
        _sale(
          day: day,
          index: i,
          number: number++,
          at: open.add(Duration(minutes: minutes[i] + day % 7)),
        ),
      );
    }
  }
  final open = _openedToday();
  final passed = DateTime.now().difference(open).inMinutes;
  for (var i = 0; i < 9; i++) {
    result.add(
      _sale(
        day: 0,
        index: i,
        number: number++,
        at: open.add(Duration(minutes: passed * (i + 1) ~/ 10)),
      ),
    );
  }
  // One refund, so reports and history show how it looks.
  final refunded = result.lastWhere((s) => s['id'] == 's1-2');
  final lines = (refunded['ticket'] as Json)['lines'] as List<Json>;
  final line = lines.last;
  final options = line['options'] as List<Json>;
  final unit =
      (line['priceCents'] as int) +
      options.fold<int>(0, (s, o) => s + (o['priceCents'] as int));
  refunded['refunds'] = [
    {
      'units': {
        [
          line['itemId'],
          line['priceCents'],
          ...options.map((o) => o['name']),
          '',
        ].join('|'): 1,
      },
      'cents': (unit * 1.08).round(),
      'method': 'card',
      'reason': 'Wrong order',
      'staff': 'Alex Morgan',
      'at': _midnight(1).add(const Duration(hours: 9)).toIso8601String(),
    },
  ];
  return result.reversed.toList();
}

List<Json> seedShifts() {
  final sales = seedSales();
  int cash(int day) => sales
      .where((s) => s['shiftId'] == 'k$day')
      .expand((s) => s['payments'] as List<Json>)
      .where((p) => p['method'] == 'cash')
      .fold(0, (sum, p) => sum + (p['cents'] as int));
  const differences = [0, -350, 0, 20, 0, -60, 0, 0, 100, 0];
  return [
    {
      'id': 'k0',
      'openedAt': _openedToday().toIso8601String(),
      'openedBy': 'Alex Morgan',
      'floatCents': 15000,
      'movements': [
        {
          'cents': -1250,
          'reason': 'Lemons and mint',
          'staff': 'Alex Morgan',
          'at': _openedToday()
              .add(const Duration(minutes: 1))
              .toIso8601String(),
        },
      ],
      'closedAt': null,
      'closedBy': '',
      'countedCents': null,
      'note': '',
    },
    for (var day = 1; day < 10; day++)
      {
        'id': 'k$day',
        'openedAt': _midnight(
          day,
        ).add(const Duration(hours: 7, minutes: 20)).toIso8601String(),
        'openedBy': _staff[day % 3],
        'floatCents': 15000,
        'movements': [
          if (day == 4)
            {
              'cents': -4000,
              'reason': 'Milk delivery',
              'staff': 'Jonas Wirth',
              'at': _midnight(
                day,
              ).add(const Duration(hours: 10)).toIso8601String(),
            },
        ],
        'closedAt': _midnight(
          day,
        ).add(const Duration(hours: 17, minutes: 10)).toIso8601String(),
        'closedBy': _staff[(day + 1) % 3],
        'countedCents':
            15000 + cash(day) - (day == 4 ? 4000 : 0) + differences[day],
        'note': day == 1 ? 'Busy lunch, one large bill changed twice.' : '',
      },
  ];
}

List<Json> seedOpenTickets() => [
  for (final (id, name, hours, items) in [
    ('t1', 'Table 4', 0.4, [(1, 2), (9, 1), (13, 1)]),
    ('t2', 'Window seat', 0.9, [(2, 1), (10, 1)]),
    ('t3', 'Terrace 2', 3.4, [(14, 2), (6, 2)]),
  ])
    {
      'id': id,
      'openedAt': seedAgo(hours / 24),
      'staff': _staff[id.codeUnitAt(1) % 3],
      'ticket': {
        'name': name,
        'lines': [for (final (item, quantity) in items) _line(item, quantity)],
        'discountPercent': 0,
        'taxPercent': 8,
        'customerId': null,
        'hasReward': false,
      },
    },
];
