import 'package:recordbox/core/core.dart';

import 'seed_helpers.dart';

String seedIso(int daysAgo, [int hour = 20, int minute = 0]) =>
    seedDate(daysAgo, hour, minute).toIso8601String();

final List<Json> seedShelves = [
  {'id': 's1', 'name': 'Living room, top', 'capacity': 40},
  {'id': 's2', 'name': 'Living room, bottom', 'capacity': 40},
  {'id': 's3', 'name': 'Party crate', 'capacity': 4},
];

/// Listens as `record daysAgo minutes sides`.
final List<Json> seedSpins = [
  for (final (i, row) in const [
    'v2 1 21 A',
    'v4 1 38 AB',
    'v17 2 34 AB',
    'v16 2 24 AB',
    'v1 3 42 AB',
    'v8 4 36 AB',
    'v12 5 33 AB',
    'v2 6 40 AB',
    'v14 8 19 A',
    'v16 9 24 AB',
    'v1 10 42 AB',
    'v7 11 62 ABCD',
    'v19 12 34 AB',
    'v4 14 38 AB',
    'v2 15 40 AB',
    'v8 17 36 AB',
    'v5 18 20 A',
    'v9 20 35 AB',
    'v1 22 42 AB',
    'v13 24 17 A',
    'v10 26 37 AB',
    'v8 28 36 AB',
    'v6 30 14 AB',
    'v1 33 42 AB',
    'v18 35 30 AB',
    'v3 38 35 AB',
    'v8 41 36 AB',
    'v1 45 42 AB',
    'v8 52 36 AB',
    'v5 58 40 AB',
    'v8 66 36 AB',
    'v11 71 34 AB',
    'v8 80 18 A',
    'v8 95 36 AB',
  ].map((r) => r.split(' ')).indexed)
    {
      'id': 'p$i',
      'recordId': row[0],
      'at': seedIso(int.parse(row[1]), i.isEven ? 21 : 19, i * 7 % 60),
      'seconds': int.parse(row[2]) * 60,
      'sides': row[3].split(''),
    },
];

final List<Json> seedStyli = [
  {
    'id': 'y1',
    'name': 'Ortell Red elliptical',
    'fittedAt': seedIso(120, 10),
    'lifeHours': 500,
    'priorHours': 436,
  },
];

final List<Json> seedLoans = [
  {
    'id': 'l1',
    'recordId': 'v9',
    'borrower': 'Jonas Reed',
    'lentAt': seedIso(19),
    'dueAt': seedIso(5),
    'returnedAt': null,
    'note': 'For his radio show.',
  },
  {
    'id': 'l2',
    'recordId': 'v15',
    'borrower': 'Priya Shah',
    'lentAt': seedIso(12),
    'dueAt': seedIso(-2),
    'returnedAt': null,
    'note': '',
  },
  {
    'id': 'l3',
    'recordId': 'v5',
    'borrower': 'Jonas Reed',
    'lentAt': seedIso(50),
    'dueAt': seedIso(36),
    'returnedAt': seedIso(34),
    'note': '',
  },
  {
    'id': 'l4',
    'recordId': 'v10',
    'borrower': 'Mina Okafor',
    'lentAt': seedIso(75),
    'dueAt': seedIso(61),
    'returnedAt': seedIso(64),
    'note': 'Came back cleaner than it left.',
  },
];
