import 'package:comicverse/core/core.dart';

String _ago(int days) =>
    DateTime.now().subtract(Duration(days: days)).toIso8601String();

int _nextId = 0;

/// Copies described as `issue grade paidCents daysAgo [variant] [signed]`.
List<Json> _copies(String series, String? box, List<String> rows) => [
  for (final row in rows.map((r) => r.split(' ')))
    {
      'id': 'c${_nextId++}',
      'seriesId': series,
      'issue': int.parse(row[0]),
      'grade': row[1],
      'paidCents': int.parse(row[2]),
      'acquired': _ago(int.parse(row[3])),
      'boxId': box,
      'variant': row.length > 4 ? row[4] : 'Standard',
      'isSigned': row.length > 5,
      'notes': row.length > 5 ? 'Signed at Harbour City Comic Fair' : '',
    },
];

final List<Json> seedCopies = [
  ..._copies('s1', 'b1', [
    '1 mint 4200 410 Variant signed',
    '2 nearMint 399 380',
    '3 nearMint 399 350',
    '4 veryFine 250 340',
    '6 nearMint 399 250',
    '7 fine 1200 90',
    '9 nearMint 399 60',
    '10 nearMint 399 30',
  ]),
  ..._copies('s2', 'b1', [
    '1 nearMint 1800 300 Foil',
    '2 veryFine 450 290',
    '3 nearMint 450 200',
    '5 nearMint 450 130',
  ]),
  ..._copies('s3', 'b2', [
    '1 veryFine 900 420',
    '2 fine 300 420',
    '3 fine 300 420',
    '4 nearMint 499 210',
    '5 nearMint 499 160',
    '6 nearMint 499 100',
  ]),
  ..._copies('s4', 'b1', [
    '1 nearMint 1500 220',
    '5 mint 2600 75 Variant',
    '9 nearMint 350 40',
  ]),
  ..._copies('s6', 'b2', [
    '1 good 700 700',
    '2 veryGood 200 690',
    '3 fine 200 680',
    '10 nearMint 2100 45',
  ]),
  ..._copies('s8', 'b1', ['1 nearMint 375 150', '2 nearMint 1400 120']),
  ..._copies('s10', 'b2', ['1 mint 3900 310 Foil']),
  ..._copies('s11', null, [
    '1 veryFine 850 25',
    '2 veryFine 200 25',
    '12 nearMint 1600 12',
  ]),
  ..._copies('s14', 'b3', [
    '8 nearMint 1500 95',
    '9 nearMint 350 80',
    '10 nearMint 350 66',
  ]),
];

Json _read(String ref, int daysAgo, [int rating = 0, String note = '']) => {
  'id': ref,
  'page': 5,
  'updatedAt': _ago(daysAgo),
  'finishedAt': _ago(daysAgo),
  'rating': rating,
  'note': note,
};

Json _started(String ref, int page, int daysAgo) => {
  'id': ref,
  'page': page,
  'updatedAt': _ago(daysAgo),
  'finishedAt': null,
  'rating': 0,
  'note': '',
};

final List<Json> seedProgress = [
  _started('s1-5', 3, 0),
  _started('s8-3', 1, 2),
  _started('s13-1', 2, 6),
  _read('s1-4', 1, 5, 'The rooftop chase is the best page Penn has drawn.'),
  _read('s1-3', 3, 4),
  _read('s1-2', 4, 4),
  _read('s1-1', 9, 5, 'Hooked from the first storm panel.'),
  _read('s2-1', 11, 4),
  _read('s2-2', 12, 3),
  _read('s8-1', 15, 4),
  _read('s8-2', 16, 5, 'Inspector Bell deserves her own series.'),
  _read('s3-1', 19, 4),
  _read('s3-2', 20, 4),
  _read('s3-3', 23, 5),
  _read('s3-4', 24, 5),
  _read('s6-1', 29, 3),
  _read('s6-2', 31, 3),
  _read('s4-1', 33, 5),
  _read('s4-2', 34, 4),
  _read('s4-3', 36, 4),
  _read('s10-1', 40, 5, 'Read this one with the lights on.'),
  _read('s11-1', 44, 4),
  _read('s11-2', 45, 3),
  _read('s14-8', 50, 4),
];

final List<Json> seedBoxes = [
  {
    'id': 'b1',
    'name': 'Current runs',
    'location': 'Living room shelf',
    'capacity': 30,
  },
  {
    'id': 'b2',
    'name': 'Horror and classics',
    'location': 'Wardrobe, top',
    'capacity': 12,
  },
  {'id': 'b3', 'name': 'To sort', 'location': 'Under the desk', 'capacity': 20},
];

final List<Json> seedLists = [
  {
    'id': 'l1',
    'name': 'Gridfall crossover',
    'description': 'Volt Runner and Captain Halcyon, in story order.',
    'issues': ['s1-1', 's1-2', 's6-1', 's1-3', 's6-2', 's1-4', 's6-3', 's1-5'],
  },
  {
    'id': 'l2',
    'name': 'October shivers',
    'description': 'One spooky issue a night.',
    'issues': ['s10-1', 's3-1', 's15-1', 's3-2', 's10-2', 's15-2', 's13-1'],
  },
  {
    'id': 'l3',
    'name': 'First issues worth trying',
    'description': 'Loans for friends who say they do not read comics.',
    'issues': ['s1-1', 's4-1', 's2-1', 's8-1', 's11-1'],
  },
];

Json _order(String ref, int days, {bool picked = true}) => {
  'id': ref,
  'isPickedUp': picked,
  'resolvedAt': _ago(days),
  'copyId': null,
};

/// Decisions on recent releases. Issues without an entry are
/// still waiting at the shop.
final List<Json> seedOrders = [
  _order('s1-11', 12),
  _order('s1-10', 26),
  _order('s1-9', 40),
  _order('s2-8', 19),
  _order('s2-7', 47),
  _order('s4-9', 12),
  _order('s4-8', 26, picked: false),
  _order('s4-7', 40, picked: false),
  _order('s6-14', 1),
  _order('s6-13', 28),
  _order('s8-6', 34),
];
