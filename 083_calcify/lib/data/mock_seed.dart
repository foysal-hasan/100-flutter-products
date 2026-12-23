import 'package:calcify/core/core.dart';

import 'seed_formulas.dart';

const _samples = [
  ('1249×3', '3747', 1, 'Chairs for the studio', true),
  ('84.5+15%', '97.175', 2, '', false),
  ('(18+24)÷6', '7', 4, '', false),
  ('√144', '12', 7, '', false),
  ('62.4×vat', '12.48', 9, 'VAT on the lamp', false),
  ('sin(30)', '0.5', 26, '', false),
  ('2^10', '1024', 28, '', false),
  ('5!', '120', 30, '', false),
  ('1840−rent', '640', 33, 'Left after rent', false),
  ('360÷7.5', '48', 50, '', false),
  ('log(1000)', '3', 52, '', false),
  ('79.99−20%', '63.992', 75, 'Headphones in the sale', true),
  ('12.5×12.5', '156.25', 77, '', false),
  ('3.6×2.4×0.15', '1.296', 98, 'Concrete, cubic metres', false),
  ('2π×6371', '40030.1735921', 121, '', false),
  ('(1+0.04)^10', '1.48024428492', 124, '', false),
  ('7×24×60', '10080', 146, 'Minutes in a week', false),
];

const _sheets = [
  (
    'Kitchen renovation',
    '# Materials\n'
        'Cabinets: 2,450\n'
        'Worktop: 3.2 * 185\n'
        'Tiles: 14 * 32.5\n'
        'materials = total\n'
        '\n'
        '# Work\n'
        'Fitter: 6 * 240\n'
        'Electrician: 380\n'
        'labour = total\n'
        '\n'
        '# Everything\n'
        'Subtotal: materials + labour\n'
        'With 10% spare: prev + 10%',
    3,
  ),
  (
    'Monthly budget',
    'income = 3,200\n'
        '\n'
        '# Fixed costs\n'
        'Rent: rent\n'
        'Phone and internet: 58\n'
        'Transport: 74.5\n'
        'fixed = total\n'
        '\n'
        '# What is left\n'
        'left = income - fixed\n'
        'Per week: left / 4.35',
    20,
  ),
  (
    'Road trip fuel',
    'distance = 1,240\n'
        'Litres per 100 km: 6.4\n'
        'litres = distance / 100 * prev\n'
        'Cost: litres * 1.72\n'
        'Each of 3: prev / 3',
    70,
  ),
  (
    'Pizza dough for 6',
    'flour = 6 * 160\n'
        'Water: flour * 65%\n'
        'Salt: flour * 2.8%\n'
        'Yeast: flour * 0.3%',
    190,
  ),
];

String _hoursAgo(int hours) =>
    DateTime.now().subtract(Duration(hours: hours)).toIso8601String();

final MockSeed mockSeed = {
  'calculations': [
    for (final (i, (expression, result, hours, note, isPinned))
        in _samples.indexed)
      {
        'id': 'h$i',
        'expression': expression,
        'result': result,
        'createdAt': _hoursAgo(hours),
        'note': note,
        'isPinned': isPinned,
      },
  ],
  'variables': [
    {'id': 'v1', 'name': 'rent', 'value': 1200, 'note': 'Flat, per month'},
    {'id': 'v2', 'name': 'vat', 'value': 0.2, 'note': 'Standard rate'},
    {'id': 'v3', 'name': 'rate', 'value': 65, 'note': 'My hourly rate'},
    {'id': 'v4', 'name': 'g', 'value': 9.80665, 'note': 'Gravity, m/s²'},
  ],
  'sheets': [
    for (final (i, (title, text, hours)) in _sheets.indexed)
      {
        'id': 's$i',
        'title': title,
        'text': text,
        'updatedAt': _hoursAgo(hours),
      },
  ],
  'formulas': seedFormulas,
  'plots': [
    {'id': 'p1', 'expression': 'x^2−3', 'color': 0, 'isVisible': true},
    {'id': 'p2', 'expression': '2sin(x)', 'color': 1, 'isVisible': true},
    {'id': 'p3', 'expression': '0.5x+1', 'color': 2, 'isVisible': false},
  ],
};
