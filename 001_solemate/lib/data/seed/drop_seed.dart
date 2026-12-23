import 'package:solemate/core/core.dart';

import 'sneaker_seed.dart';

Json _drop(
  String id,
  String sneakerId,
  String kind, {
  required int opens,
  required int closes,
  required int pairs,
  required String story,
  int winRate = 0,
}) => {
  'id': id,
  'sneakerId': sneakerId,
  'kind': kind,
  'opensAt': fromNow(hours: opens),
  'closesAt': fromNow(hours: closes),
  'pairs': pairs,
  'winRate': winRate,
  'story': story,
};

final List<Json> dropSeed = [
  _drop(
    'd1',
    'x1',
    'draw',
    opens: -20,
    closes: 6,
    pairs: 120,
    winRate: 35,
    story:
        'Every upper was dipped by hand in iron-rich clay, then baked dry. '
        'The dye settles differently each time, so your pair is yours only.',
  ),
  _drop(
    'd2',
    'x3',
    'release',
    opens: -4,
    closes: 44,
    pairs: 80,
    story:
        'Twelve recycled bottles in each upper, dyed once to save water. '
        'Made with the Norrfell trail crew, who asked for less shine.',
  ),
  _drop(
    'd3',
    'x2',
    'draw',
    opens: 31,
    closes: 79,
    pairs: 60,
    winRate: 25,
    story:
        'Rimline shot the northern lights from an outdoor court for three '
        'winters. The panels shift from teal to mint as you move.',
  ),
  _drop(
    'd4',
    'x5',
    'draw',
    opens: 126,
    closes: 174,
    pairs: 40,
    winRate: 15,
    story:
        'A prototype plate, a thinner upper and nothing else. Forty pairs '
        'left the lab. This is all of them.',
  ),
  _drop(
    'd5',
    'x4',
    'draw',
    opens: -60,
    closes: -6,
    pairs: 100,
    winRate: 30,
    story:
        'We found the original 1984 last in a factory loft and rebuilt the '
        'shoe around it, cream leather and burgundy lining included.',
  ),
  _drop(
    'd6',
    'x6',
    'draw',
    opens: -200,
    closes: -150,
    pairs: 50,
    winRate: 20,
    story: 'Wool felt dyed with seaweed from a single bay, finished with cork.',
  ),
];

/// d5 is won and waiting to be bought; d6 was missed.
final List<Json> dropEntrySeed = [
  {
    'id': 'd5',
    'size': 42,
    'enteredAt': fromNow(hours: -40),
    'ticket': 12,
    'purchased': false,
  },
  {
    'id': 'd6',
    'size': 42,
    'enteredAt': fromNow(hours: -180),
    'ticket': 71,
    'purchased': false,
  },
];

/// s6 in 42 restocked recently; the others are still waiting.
final List<Json> sizeAlertSeed = [
  {
    'id': 's6-42',
    'sneakerId': 's6',
    'size': 42,
    'createdAt': fromNow(days: -9),
  },
  {
    'id': 's10-42',
    'sneakerId': 's10',
    'size': 42,
    'createdAt': fromNow(days: -3),
  },
  {
    'id': 's4-43',
    'sneakerId': 's4',
    'size': 43,
    'createdAt': fromNow(days: -1),
  },
];

final List<Json> savedSeed = [
  {'id': 's6', 'priceWhenSaved': 179},
  {'id': 's9', 'priceWhenSaved': 199},
  {'id': 's15', 'priceWhenSaved': 118},
  {'id': 's2', 'priceWhenSaved': 110},
];
