import 'package:gadgetry/core/core.dart';

import 'gadget_seed_more.dart';

String daysAgo(num days) => DateTime.now()
    .subtract(Duration(minutes: (days * 1440).round()))
    .toIso8601String();

typedef SpecSeed = (String label, String value, num? amount, String? trait);

/// Specs where a smaller number wins.
const _lowerIsBetter = {'Weight'};

Json gadget(
  String id,
  String name,
  String category,
  String kind,
  int color,
  int stock,
  String summary,
  Map<num, num> prices,
  List<SpecSeed> specs, {
  Map<String, num> configurations = const {},
  List<String> worksWith = const [],
  List<String> inTheBox = const [],
}) => {
  'id': id,
  'name': name,
  'category': category,
  'kind': kind,
  'color': color,
  'stock': stock,
  'summary': summary,
  'prices': [
    for (final MapEntry(key: age, value: price) in prices.entries)
      {'since': daysAgo(age), 'price': price},
  ],
  'specs': [
    for (final (label, value, amount, trait) in specs)
      {
        'label': label,
        'value': value,
        'amount': amount,
        'trait': trait,
        'lowerIsBetter': _lowerIsBetter.contains(label),
      },
  ],
  'configurations': [
    for (final MapEntry(key: label, value: surcharge) in configurations.entries)
      {'label': label, 'surcharge': surcharge},
  ],
  'worksWith': worksWith,
  'inTheBox': inTheBox,
};

const speedTrait = 'performance';
const batteryTrait = 'battery';
const screenTrait = 'screen';
const lightTrait = 'portability';

List<SpecSeed> phoneSpecs(
  String display,
  num nits,
  String chip,
  num bench,
  num battery,
  num weight,
  String camera,
) => [
  ('Display', display, null, null),
  ('Brightness', '$nits nits', nits, screenTrait),
  ('Chip', chip, null, null),
  ('Speed test', '$bench points', bench, speedTrait),
  ('Battery', '$battery mAh', battery, batteryTrait),
  ('Weight', '$weight g', weight, lightTrait),
  ('Main camera', camera, null, null),
];

List<SpecSeed> laptopSpecs(
  String display,
  num pixels,
  String chip,
  num bench,
  num hours,
  num weight,
  String ports,
) => [
  ('Display', display, null, null),
  ('Sharpness', '$pixels ppi', pixels, screenTrait),
  ('Chip', chip, null, null),
  ('Speed test', '$bench points', bench, speedTrait),
  ('Battery', '$hours hours', hours, batteryTrait),
  ('Weight', '$weight kg', weight, lightTrait),
  ('Ports', ports, null, null),
];

List<SpecSeed> audioSpecs(
  String cancelling,
  num decibel,
  num hours,
  num weight,
  String codec,
) => [
  ('Noise cancelling', cancelling, null, null),
  ('Quieter by', '$decibel dB', decibel, screenTrait),
  ('Battery', '$hours hours', hours, batteryTrait),
  ('Weight', '$weight g', weight, lightTrait),
  ('Codecs', codec, null, null),
];

const phoneStorage = {'128 GB': 0, '256 GB': 100, '512 GB': 240};
const laptopMemory = {
  '16 GB, 512 GB': 0,
  '16 GB, 1 TB': 200,
  '32 GB, 1 TB': 480,
};
const phoneBox = ['USB-C cable', 'SIM tool'];
const laptopBox = ['65 W charger', 'USB-C cable', 'Cleaning cloth'];

final List<Json> gadgetSeed = [
  gadget(
    'd1',
    'Pixelon 9',
    'Phones',
    'phone',
    0xFF2457F5,
    14,
    'The easy recommendation: bright, quick and light on extras.',
    {120: 849, 74: 829, 31: 799, 3: 729},
    phoneSpecs(
      '6.3 in OLED, 120 Hz',
      2700,
      'Tensile G4',
      1880,
      4700,
      198,
      '50 MP, stabilised',
    ),
    configurations: phoneStorage,
    inTheBox: phoneBox,
  ),
  gadget(
    'd2',
    'Nova Fold',
    'Phones',
    'fold',
    0xFF5B4BB7,
    3,
    'A phone that opens into a small tablet.',
    {140: 1699, 88: 1599, 20: 1499},
    phoneSpecs(
      '7.6 in foldable, 120 Hz',
      2600,
      'Orbit 8',
      2210,
      4400,
      239,
      '50 MP, stabilised',
    ),
    configurations: {'256 GB': 0, '512 GB': 140},
    inTheBox: phoneBox,
  ),
  gadget(
    'd3',
    'Lumo Mini',
    'Phones',
    'phone',
    0xFFE0A100,
    22,
    'Small enough for one hand, cheap enough to not baby it.',
    {110: 479, 60: 449},
    phoneSpecs('5.4 in OLED, 60 Hz', 1200, 'Orbit 6', 980, 3300, 141, '48 MP'),
    configurations: {'128 GB': 0, '256 GB': 60},
    inTheBox: phoneBox,
  ),
  gadget(
    'd14',
    'Pixelon 9 Max',
    'Phones',
    'phone',
    0xFF39435C,
    6,
    'The biggest screen and battery in the range.',
    {120: 1099, 45: 1049},
    phoneSpecs(
      '6.8 in OLED, 120 Hz',
      3000,
      'Tensile G4',
      1910,
      5200,
      228,
      '50 MP, 5x zoom',
    ),
    configurations: phoneStorage,
    inTheBox: phoneBox,
  ),
  gadget(
    'd4',
    'AeroBook 14',
    'Laptops',
    'laptop',
    0xFF7C8AA5,
    9,
    'All day away from the charger, all year in your bag.',
    {150: 1399, 95: 1349, 40: 1299, 6: 1199},
    laptopSpecs(
      '14 in, 2880 x 1800',
      242,
      'Helix M2, 10 core',
      11800,
      17,
      1.24,
      '2 USB-C, HDMI',
    ),
    configurations: laptopMemory,
    inTheBox: laptopBox,
  ),
  gadget(
    'd5',
    'Forge 16 Creator',
    'Laptops',
    'laptop',
    0xFF2B2F3A,
    4,
    'Mini-LED and sixteen cores for video, code and heat.',
    {130: 2399, 70: 2299, 25: 2199},
    laptopSpecs(
      '16 in mini-LED, 120 Hz',
      254,
      'Helix X, 16 core',
      19400,
      11,
      2.1,
      '3 USB-C, HDMI, SD',
    ),
    configurations: {'32 GB, 1 TB': 0, '64 GB, 2 TB': 700},
    inTheBox: laptopBox,
  ),
  gadget(
    'd6',
    'Slate Go 13',
    'Laptops',
    'laptop',
    0xFF3E8E7E,
    18,
    'Notes, lectures and films without the weight or the price.',
    {100: 749, 52: 699},
    laptopSpecs(
      '13.3 in, 1920 x 1200',
      170,
      'Helix S, 6 core',
      6200,
      14,
      1.1,
      '2 USB-C',
    ),
    configurations: {'8 GB, 256 GB': 0, '16 GB, 512 GB': 180},
    inTheBox: laptopBox,
  ),
  gadget(
    'd15',
    'AeroBook 16',
    'Laptops',
    'laptop',
    0xFF9AA7C0,
    7,
    'The AeroBook with room for two documents side by side.',
    {115: 1649, 35: 1599},
    laptopSpecs(
      '16 in, 2880 x 1800',
      212,
      'Helix M2, 12 core',
      13100,
      19,
      1.58,
      '3 USB-C, HDMI',
    ),
    configurations: laptopMemory,
    inTheBox: laptopBox,
  ),
  ...moreGadgets,
];
