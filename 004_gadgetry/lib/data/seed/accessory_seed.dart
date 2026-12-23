import 'package:gadgetry/core/core.dart';

import 'gadget_seed.dart';

Json _accessory(
  String id,
  String name,
  String kind,
  int color,
  int stock,
  num price,
  String summary,
  List<String> worksWith,
  Map<String, String> specs,
) => gadget(
  id,
  name,
  'Accessories',
  kind,
  color,
  stock,
  summary,
  {90: price},
  [for (final e in specs.entries) (e.key, e.value, null, null)],
  worksWith: worksWith,
);

const _phones = ['d1', 'd2', 'd3', 'd14'];
const _laptops = ['d4', 'd5', 'd6', 'd15'];

final List<Json> accessorySeed = [
  _accessory(
    'x1',
    'Volt 65 Charger',
    'charger',
    0xFF4A5568,
    30,
    49,
    'One plug for laptop and phone, small as a matchbox.',
    [..._phones, 'd4', 'd6', 'd15'],
    {'Power': '65 W', 'Outputs': '2 USB-C, 1 USB-A'},
  ),
  _accessory(
    'x2',
    'Volt 140 Charger',
    'charger',
    0xFF1F2937,
    12,
    99,
    'Full speed for the largest laptops.',
    _laptops,
    {'Power': '140 W', 'Outputs': '3 USB-C'},
  ),
  _accessory(
    'x3',
    'Dock 7 Hub',
    'hub',
    0xFF7C8AA5,
    21,
    79,
    'Seven ports your laptop forgot.',
    _laptops,
    {'Ports': 'HDMI, SD, Ethernet, 4 USB', 'Pass-through': '100 W'},
  ),
  _accessory(
    'x4',
    'Felt Sleeve 14',
    'sleeve',
    0xFF8D6E63,
    26,
    39,
    'Wool felt with a magnetic lid.',
    ['d4', 'd6'],
    {'Fits': 'Up to 14 inches', 'Material': 'Wool felt'},
  ),
  _accessory(
    'x5',
    'Reserve 10K',
    'powerBank',
    0xFF00897B,
    19,
    45,
    'Two full phone charges in a coat pocket.',
    [..._phones, 'd8', 'd10', 'd13'],
    {'Capacity': '10,000 mAh', 'Power': '30 W'},
  ),
];
