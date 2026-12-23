import 'package:budgetbee/core/core.dart';

/// Sample household budget: four finished months and the current one. Days of
/// the running month are scaled so nothing lies in the future.
final MockSeed mockSeed = _build(DateTime.now());

const _history = 4;

MockSeed _build(DateTime now) {
  DateTime day(int monthsAgo, int day) => DateTime(
    now.year,
    now.month - monthsAgo,
    monthsAgo > 0 ? day : 1 + (day - 1) * (now.day - 1) ~/ 27,
    9 + day % 9,
  );
  DateTime ahead(int days) => DateTime(now.year, now.month, now.day + days);

  var serial = 0;
  Json spend(
    int monthsAgo,
    int on,
    String payee,
    Map<String, num> splits, {
    String memo = '',
    String? billId,
  }) => {
    'id': 's${++serial}',
    'payee': payee,
    'date': day(monthsAgo, on).toIso8601String(),
    'splits': [
      for (final MapEntry(:key, :value) in splits.entries)
        {'envelopeId': key, 'amount': value},
    ],
    'memo': memo,
    'cleared': monthsAgo > 0 || on < 16,
    'billId': billId,
  };

  return {
    'envelopes': [
      for (final (i, e) in _envelopes.indexed)
        {
          'id': e.$1,
          'name': e.$2,
          'icon': e.$3,
          'color': e.$4,
          'limit': e.$5,
          'group': e.$6,
          'rollover': e.$7,
          'archived': false,
          'goal': e.$8,
          'position': i,
        },
    ],
    'assignments': [
      for (var ago = _history; ago >= 0; ago--)
        for (final e in _envelopes)
          {
            'id': '${e.$1}-${day(ago, 1).year}-${day(ago, 1).month}',
            'envelopeId': e.$1,
            'month': DateTime(now.year, now.month - ago).toIso8601String(),
            'amount': ago == 0 && e.$1 == 'holiday' ? 60 : e.$5,
          },
    ],
    'incomes': [
      for (var ago = _history; ago >= 0; ago--)
        {
          'id': 'in$ago',
          'source': 'Kitebridge Labs salary',
          'amount': 3050,
          'date': day(ago, 1).toIso8601String(),
        },
      for (final (id, source, amount, ago, on) in const [
        ('f1', 'Freelance illustration', 260, 3, 12),
        ('f2', 'Sold old bicycle', 140, 1, 18),
        ('f3', 'Freelance illustration', 180, 0, 9),
      ])
        {
          'id': id,
          'source': source,
          'amount': amount,
          'date': day(ago, on).toIso8601String(),
        },
    ],
    'moves': [
      for (final (id, from, to, amount, ago, on) in const [
        ('m1', 'clothing', 'dining', 25, 2, 21),
        ('m2', 'fun', 'health', 30, 1, 14),
        ('m3', 'clothing', 'groceries', 20, 0, 12),
      ])
        {
          'id': id,
          'fromId': from,
          'toId': to,
          'amount': amount,
          'date': day(ago, on).toIso8601String(),
        },
    ],
    'spends': [
      for (var ago = 0; ago <= _history; ago++) ...[
        spend(ago, 1, 'Alder Court Rentals', {'rent': 1250}, billId: 'b1'),
        for (final (on, payee, envelope, amounts) in _monthly)
          if (amounts[ago] > 0) spend(ago, on, payee, {envelope: amounts[ago]}),
      ],
      spend(0, 25, 'Harbour Superstore', {
        'groceries': 58.40,
        'gifts': 24.00,
        'health': 11.60,
      }, memo: 'Weekly shop plus a birthday card and vitamins'),
      spend(0, 18, 'Juniper & Co', {
        'clothing': 48.00,
      }, memo: 'Winter gloves, keep the receipt'),
      spend(2, 9, 'Harbour Superstore', {'groceries': 71.20, 'gifts': 35.50}),
      spend(3, 20, 'Skylark Air', {
        'holiday': 214.00,
      }, memo: 'Return flight, spring trip'),
      spend(1, 16, 'Smile Dental Practice', {
        'health': 85.00,
      }, memo: 'Check-up and cleaning'),
    ],
    'bills': [
      for (final (id, name, envelope, amount, cadence, due, paused) in const [
        ('b2', 'Brightwave Electricity', 'utilities', 78.40, 'monthly', -1, 0),
        ('b3', 'Lumen Internet', 'utilities', 39.00, 'monthly', 2, 0),
        ('b4', 'Metro monthly pass', 'transport', 64.00, 'monthly', 5, 0),
        ('b5', 'Lantern Streaming', 'subs', 13.99, 'monthly', 6, 0),
        ('b6', 'Contents insurance', 'subs', 54.00, 'quarterly', 19, 0),
        ('b7', 'Riverside Gym', 'health', 11.50, 'fortnightly', 9, 0),
        ('b8', 'Bee Conservancy gift', 'gifts', 40.00, 'yearly', 74, 0),
        ('b9', 'Pottery class', 'fun', 22.00, 'weekly', 12, 1),
      ])
        _bill(id, name, envelope, amount, cadence, ahead(due), paused == 1),
      _bill(
        'b1',
        'Alder Court Rentals',
        'rent',
        1250,
        'monthly',
        DateTime(now.year, now.month + 1),
        false,
      ),
    ],
  };
}

Json _bill(
  String id,
  String name,
  String envelopeId,
  num amount,
  String cadence,
  DateTime due,
  bool paused,
) => {
  'id': id,
  'name': name,
  'envelopeId': envelopeId,
  'amount': amount,
  'cadence': cadence,
  'nextDue': due.toIso8601String(),
  'anchorDay': due.day,
  'paused': paused,
};

/// id, name, icon, colour, plan, group, rollover, goal
const _envelopes = [
  ('rent', 'Rent', 'home', 0xFF7048E8, 1250, 'essentials', false, null),
  (
    'groceries',
    'Groceries',
    'cart',
    0xFF2F9E44,
    480,
    'essentials',
    false,
    null,
  ),
  ('utilities', 'Utilities', 'bolt', 0xFFE67700, 165, 'essentials', true, null),
  ('transport', 'Transport', 'car', 0xFF1C7ED6, 140, 'essentials', false, null),
  ('health', 'Health', 'health', 0xFF0CA678, 70, 'essentials', true, null),
  ('dining', 'Dining out', 'food', 0xFFE8590C, 180, 'lifestyle', false, null),
  ('fun', 'Fun', 'fun', 0xFFD6336C, 110, 'lifestyle', false, null),
  ('clothing', 'Clothing', 'shirt', 0xFF9C36B5, 80, 'lifestyle', true, null),
  ('subs', 'Subscriptions', 'play', 0xFF3B5BDB, 45, 'lifestyle', true, null),
  (
    'emergency',
    'Rainy day',
    'umbrella',
    0xFF1098AD,
    550,
    'savings',
    true,
    5000,
  ),
  ('holiday', 'Spring trip', 'travel', 0xFF4263EB, 240, 'savings', true, 1200),
  ('gifts', 'Gifts', 'gift', 0xFFC2255C, 50, 'savings', true, null),
];

/// day, payee, envelope, amounts from this month back to four months ago
const _monthly = [
  (2, 'Fern & Field Market', 'groceries', [84.20, 91.35, 78.60, 88.10, 95.40]),
  (3, 'Metro top-up', 'transport', [30.00, 30.00, 20.00, 30.00, 40.00]),
  (4, 'Copper Kettle Cafe', 'dining', [17.80, 14.20, 21.50, 12.90, 16.40]),
  (6, 'Corner Bakery', 'groceries', [12.40, 9.80, 15.10, 11.60, 8.90]),
  (7, 'Brightwave Electricity', 'utilities', [0, 81.10, 74.90, 69.30, 66.80]),
  (8, 'Lantern Cinema', 'fun', [24.00, 31.00, 0, 27.50, 24.00]),
  (9, 'Lumen Internet', 'utilities', [0, 39.00, 39.00, 39.00, 39.00]),
  (
    10,
    'Fern & Field Market',
    'groceries',
    [102.75, 97.30, 88.40, 110.20, 92.60],
  ),
  (11, 'Greenline Pharmacy', 'health', [21.50, 0, 18.25, 9.40, 0]),
  (13, 'Noodle Harbour', 'dining', [38.50, 42.00, 36.75, 0, 44.20]),
  (14, 'Quayside Fuel', 'transport', [52.00, 48.60, 55.10, 50.40, 47.90]),
  (15, 'Lantern Streaming', 'subs', [0, 13.99, 13.99, 13.99, 13.99]),
  (
    17,
    'Fern & Field Market',
    'groceries',
    [96.10, 84.75, 101.20, 79.90, 90.30],
  ),
  (19, 'Second Spin Records', 'fun', [46.00, 0, 38.00, 0, 22.00]),
  (21, 'Osteria Lumaca', 'dining', [142.60, 63.80, 118.40, 74.50, 58.90]),
  (22, 'Tide & Thread', 'clothing', [0, 64.00, 0, 89.00, 0]),
  (24, 'Harbour Superstore', 'groceries', [73.85, 112.40, 0, 95.60, 104.75]),
  (26, 'Climb Central', 'fun', [18.00, 18.00, 36.00, 18.00, 36.00]),
];
