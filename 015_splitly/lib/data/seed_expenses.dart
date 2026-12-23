import 'package:splitly/core/core.dart';

import '../domain/split.dart';

/// Equally split: group, title, category, payer, cents, days ago, note.
const equalExpenses = <(String, String, String, String, int, int, String)>[
  ('g2', 'Internet', 'bills', 'me', 4500, 1, ''),
  ('g1', 'Tram passes', 'transport', 'marco', 4260, 2, ''),
  ('g2', 'Weekly groceries', 'groceries', 'tess', 8635, 3, ''),
  ('g3', 'Pitch booking', 'fun', 'dev', 7500, 6, ''),
  ('g1', 'Museum tickets', 'fun', 'elin', 5600, 3, ''),
  ('g1', 'Pastries in Belem', 'food', 'me', 1840, 4, 'Worth the queue'),
  ('g1', 'Airport taxi', 'transport', 'priya', 3420, 6, ''),
  ('g4', 'Balloons and candles', 'shopping', 'noor', 2380, 7, ''),
  ('g4', 'Cake', 'food', 'me', 5400, 8, 'Lemon, no nuts'),
  ('g3', 'New match ball', 'shopping', 'me', 3200, 11, ''),
  ('g2', 'Cleaning supplies', 'groceries', 'jonas', 2790, 12, ''),
  ('g2', 'Electricity', 'bills', 'me', 9120, 16, ''),
  ('g3', 'Post-match pizza', 'food', 'noor', 6450, 13, ''),
  ('g3', 'Pitch booking', 'fun', 'dev', 7500, 13, ''),
  ('g2', 'Weekly groceries', 'groceries', 'tess', 7310, 18, ''),
  ('g3', 'Pitch booking', 'fun', 'dev', 7500, 20, ''),
  ('g2', 'Internet', 'bills', 'me', 4500, 31, ''),
  ('g2', 'Shower curtain', 'shopping', 'jonas', 2450, 36, ''),
  ('g2', 'Weekly groceries', 'groceries', 'me', 9425, 41, ''),
  ('g2', 'Electricity', 'bills', 'me', 8860, 47, ''),
  ('g2', 'Internet', 'bills', 'me', 4500, 62, ''),
  ('g2', 'Water bill', 'bills', 'tess', 6630, 70, ''),
  ('g2', 'Weekly groceries', 'groceries', 'jonas', 8125, 78, ''),
  ('g5', 'Cabin rent', 'lodging', 'me', 24000, 66, 'Two nights'),
  ('g5', 'Snow chains', 'transport', 'elin', 3900, 66, ''),
  ('g5', 'Fondue night', 'food', 'elin', 4800, 65, ''),
  ('g5', 'Lift passes', 'fun', 'elin', 3150, 65, ''),
];

/// Expenses that show the other ways to split.
List<Json> specialExpenses(String Function(int days, [int hour]) at) {
  const dinner = [
    ReceiptItem(
      name: 'Seafood rice',
      cents: 5200,
      sharedBy: ['me', 'priya', 'elin'],
    ),
    ReceiptItem(name: 'Fish soup', cents: 1450, sharedBy: ['marco']),
    ReceiptItem(
      name: 'Vinho verde',
      cents: 2600,
      sharedBy: ['me', 'priya', 'marco', 'elin'],
    ),
    ReceiptItem(name: 'Almond tart', cents: 1300, sharedBy: ['me', 'elin']),
  ];
  return [
    {
      'id': 's1',
      'groupId': 'g1',
      'title': 'Seafood dinner',
      'category': 'food',
      'paidBy': {'me': 11600},
      'shares': splitItems(11600, dinner),
      'date': at(2, 21),
      'createdBy': 'me',
      'split': {
        'mode': 'items',
        'items': [
          for (final i in dinner)
            {'name': i.name, 'cents': i.cents, 'sharedBy': i.sharedBy},
        ],
      },
      'note': '10% tip included',
    },
    {
      'id': 's2',
      'groupId': 'g1',
      'title': 'Apartment in Alfama',
      'category': 'lodging',
      'paidBy': {'priya': 30600, 'me': 18000},
      'shares': splitByWeights(48600, {
        'me': 1,
        'priya': 1,
        'marco': 1,
        'elin': 1,
      }),
      'date': at(6, 10),
      'createdBy': 'priya',
      'note': 'Three nights, deposit already back',
    },
    {
      'id': 's3',
      'groupId': 'g2',
      'title': 'Rent top-up',
      'category': 'lodging',
      'paidBy': {'jonas': 30000},
      'shares': splitByWeights(30000, {'me': 40, 'jonas': 25, 'tess': 35}),
      'date': at(24, 9),
      'createdBy': 'jonas',
      'split': {
        'mode': 'percent',
        'values': {'me': 40, 'jonas': 25, 'tess': 35},
      },
      'note': 'By room size',
    },
    {
      'id': 's4',
      'groupId': 'g4',
      'title': 'Restaurant deposit',
      'category': 'food',
      'paidBy': {'jonas': 16000},
      'shares': splitByWeights(16000, {
        'me': 1,
        'jonas': 2,
        'noor': 1,
        'priya': 1,
      }),
      'date': at(9, 15),
      'createdBy': 'jonas',
      'split': {
        'mode': 'weights',
        'values': {'me': 1, 'jonas': 2, 'noor': 1, 'priya': 1},
      },
      'note': 'Jonas brings a guest',
    },
  ];
}
