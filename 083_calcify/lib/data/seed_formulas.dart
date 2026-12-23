import 'package:calcify/core/core.dart';

Json _formula(
  String id,
  String name,
  String category,
  String expression,
  List<(String, String, String)> inputs, [
  String unit = '',
  bool isFavourite = false,
]) => {
  'id': id,
  'name': name,
  'category': category,
  'expression': expression,
  'inputs': [
    for (final (name, label, unit) in inputs)
      {'name': name, 'label': label, 'unit': unit},
  ],
  'unit': unit,
  'isFavourite': isFavourite,
};

final List<Json> seedFormulas = [
  _formula(
    'f1',
    'Body mass index',
    'health',
    'w÷(h÷100)^2',
    [('w', 'Weight', 'kg'), ('h', 'Height', 'cm')],
    '',
    true,
  ),
  _formula('f2', 'Running pace', 'health', 't÷d', [
    ('t', 'Time', 'min'),
    ('d', 'Distance', 'km'),
  ], 'min/km'),
  _formula('f3', 'Maximum heart rate', 'health', '208−0.7a', [
    ('a', 'Age', 'years'),
  ], 'bpm'),
  _formula('f4', 'Circle area', 'geometry', 'π×r^2', [('r', 'Radius', '')]),
  _formula('f5', 'Cylinder volume', 'geometry', 'π×r^2×h', [
    ('r', 'Radius', ''),
    ('h', 'Height', ''),
  ]),
  _formula('f6', 'Longest side of a right triangle', 'geometry', '√(a^2+b^2)', [
    ('a', 'Side a', ''),
    ('b', 'Side b', ''),
  ]),
  _formula('f7', 'Triangle area from an angle', 'geometry', 'a×b×sin(c)÷2', [
    ('a', 'Side a', ''),
    ('b', 'Side b', ''),
    ('c', 'Angle between', '°'),
  ]),
  _formula('f8', 'Kinetic energy', 'physics', 'm×v^2÷2', [
    ('m', 'Mass', 'kg'),
    ('v', 'Speed', 'm/s'),
  ], 'J'),
  _formula('f9', 'Ohm: current', 'physics', 'v÷r', [
    ('v', 'Voltage', 'V'),
    ('r', 'Resistance', 'Ω'),
  ], 'A'),
  _formula('f10', 'Stopping distance', 'physics', 'v^2÷(2×m×9.81)', [
    ('v', 'Speed', 'm/s'),
    ('m', 'Friction', ''),
  ], 'm'),
  _formula(
    'f11',
    'Fuel cost',
    'money',
    'd÷100×l×p',
    [
      ('d', 'Distance', 'km'),
      ('l', 'Litres per 100 km', 'L'),
      ('p', 'Price per litre', ''),
    ],
    '',
    true,
  ),
  _formula('f12', 'Profit margin', 'money', '(p−c)÷p×100', [
    ('p', 'Selling price', ''),
    ('c', 'Cost', ''),
  ], '%'),
  _formula('f13', 'Years to double', 'money', 'ln(2)÷ln(1+r÷100)', [
    ('r', 'Yearly return', '%'),
  ], 'years'),
  _formula('f14', 'Paint needed', 'home', '2×(l+w)×h×c÷s', [
    ('l', 'Room length', 'm'),
    ('w', 'Room width', 'm'),
    ('h', 'Wall height', 'm'),
    ('c', 'Coats', ''),
    ('s', 'Spread per litre', 'm²'),
  ], 'L'),
  _formula('f15', 'Running cost of an appliance', 'home', 'w÷1000×h×30×p', [
    ('w', 'Power', 'W'),
    ('h', 'Hours a day', 'h'),
    ('p', 'Price per kWh', ''),
  ], 'a month'),
  _formula(
    'f16',
    'Print spacing',
    'mine',
    '(w−n×p)÷(n+1)',
    [
      ('w', 'Wall width', 'cm'),
      ('n', 'Number of frames', ''),
      ('p', 'Frame width', 'cm'),
    ],
    'cm',
    true,
  ),
];
