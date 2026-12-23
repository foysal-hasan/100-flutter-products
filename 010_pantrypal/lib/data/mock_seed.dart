import 'package:pantrypal/core/core.dart';

import '../domain/catalog.dart';
import '../domain/clock.dart';

final DateTime _now = Clock.now();

DateTime _day(int offset) => DateTime(_now.year, _now.month, _now.day + offset);

final MockSeed mockSeed = {
  'items': [
    for (final (i, line) in _items.trim().split('\n').indexed)
      _item('i${i + 1}', line.split('|')),
  ],
  'spots': [
    for (final (id, name, kind) in const [
      ('s1', 'Fridge', 'fridge'),
      ('s2', 'Freezer', 'freezer'),
      ('s3', 'Pantry cupboard', 'cupboard'),
      ('s4', 'Spice drawer', 'cupboard'),
      ('s5', 'Counter', 'counter'),
      ('s6', 'Under the sink', 'cupboard'),
    ])
      {'id': id, 'name': name, 'kind': kind},
  ],
  'events': [
    for (final (i, line) in _events.trim().split('\n').indexed)
      _event('e$i', line.split('|')),
  ],
  'shopping': [
    _entry('l1', 'Birthday candles', 1, 'packs', 'household', 180, false),
    _entry('l2', 'Fresh basil', 1, 'pots', 'produce', 190, true),
    _entry('l3', 'Sparkling water', 6, 'bottles', 'drinks', 60, false),
  ],
};

/// `product|spot|minimum|target|batches|note`. A batch reads
/// `quantity:days until expiry[:days since opened]`.
const _items = '''
Whole milk|s1|1|3|1:6:3|
Greek yoghurt|s1|1|4|2:3,2:12|
Eggs|s1|4|12|9:11|
Cheddar|s1|0|1|1:20:11|
Butter|s1|1|2|1:34,1:52|Unsalted
Baby spinach|s1|0|1|1:1|
Carrots|s1|0|1|1:13|
Lemons|s1|2|6|4:9|
Chicken thighs|s1|0|1|1:0|
Orange juice|s1|0|1|1:12:1|
Feta|s1|0|1|1:-2|
Garden peas|s2|1|2|2:180|
Frozen berries|s2|1|2|1:240|
Salmon fillets|s2|0|2|2:60|Frozen on the day, eat within three months
Basmati rice|s3|1|3|3:300|
Penne|s3|2|4||
Rolled oats|s3|1|2|1:140|
Chickpeas|s3|2|6|5:500|
Chopped tomatoes|s3|2|6|2:420|
Peanut butter|s3|0|1|1:200:20|Crunchy, not smooth
Onions|s3|2|6|5:18|
Coffee beans|s3|0|2|1:150:9|
Smoked paprika|s4|0|1|1:420|
Sourdough|s5|0|1|1:2|
Bananas|s5|2|6|3:2,2:4|
Apples|s5|2|6|5:16|
Tomatoes|s5|2|6|4:4|
Dish soap|s6|0|2|1:900|
Kitchen roll|s6|2|6|4:2000|
''';

Product _product(String name) => catalog.firstWhere((p) => p.name == name);

Json _item(String id, List<String> c) {
  final product = _product(c[0]);
  return {
    'id': id,
    'name': product.name,
    'group': product.group.name,
    'art': product.art,
    'spotId': c[1],
    'unit': product.unit,
    'minimum': int.parse(c[2]),
    'target': int.parse(c[3]),
    'shelfDays': product.shelfDays,
    'openDays': product.openDays,
    'price': product.price,
    'note': c[5],
    'batches': [
      for (final (i, batch) in c[4].split(',').indexed)
        if (batch.isNotEmpty)
          () {
            final parts = batch.split(':').map(int.parse).toList();
            return {
              'id': '$id-$i',
              'quantity': parts[0],
              'expiresOn': _day(parts[1]).toIso8601String(),
              'addedOn': _day(
                parts[1] - product.shelfDays < -90
                    ? -30
                    : (parts[1] - product.shelfDays).clamp(-90, 0),
              ).toIso8601String(),
              'openedOn': parts.length > 2
                  ? _day(-parts[2]).toIso8601String()
                  : null,
            };
          }(),
    ],
  };
}

/// `days ago|kind|product|quantity|who|reason`.
const _events = '''
0|used|Eggs|2|Alex|
0|used|Whole milk|1|Robin|
1|bought|Orange juice|1|Alex|
1|opened|Orange juice|1|Kit|
1|used|Penne|1|Robin|
2|used|Bananas|2|Kit|
2|wasted|Salad leaves|1|Alex|Went bad early
3|opened|Whole milk|1|Alex|
4|bought|Greek yoghurt|3|Robin|
4|bought|Bananas|5|Robin|
4|bought|Chicken thighs|2|Robin|
4|bought|Sourdough|1|Robin|
5|used|Chicken thighs|1|Alex|
6|used|Chopped tomatoes|2|Alex|
7|bought|Eggs|12|Alex|
7|bought|Baby spinach|2|Alex|
7|bought|Tomatoes|6|Alex|
8|used|Baby spinach|1|Robin|
9|wasted|Sourdough|1|Alex|Expired
10|used|Cheddar|1|Kit|
11|bought|Basmati rice|2|Robin|
12|bought|Coffee beans|2|Alex|
13|used|Coffee beans|1|Alex|
15|bought|Kitchen roll|6|Robin|
18|wasted|Greek yoghurt|1|Alex|Expired
20|bought|Salmon fillets|2|Alex|
22|used|Salmon fillets|2|Robin|
24|bought|Butter|2|Alex|
26|used|Eggs|6|Alex|
28|bought|Chicken thighs|3|Robin|
30|used|Chicken thighs|3|Robin|
31|wasted|Baby spinach|1|Kit|Went bad early
33|bought|Cheddar|2|Alex|
36|bought|Whole milk|4|Robin|
38|used|Whole milk|4|Robin|
40|wasted|Bananas|3|Alex|Expired
42|bought|Coffee beans|2|Alex|
45|used|Coffee beans|2|Alex|
48|bought|Beef mince|3|Robin|
50|used|Beef mince|2|Robin|
52|wasted|Beef mince|1|Alex|Expired
56|bought|Frozen berries|3|Alex|
60|used|Frozen berries|2|Kit|
64|bought|Salmon fillets|3|Alex|
66|used|Salmon fillets|2|Alex|
68|wasted|Salmon fillets|1|Alex|Leftovers
72|bought|Eggs|24|Robin|
75|used|Eggs|18|Robin|
80|wasted|Tomatoes|3|Kit|Went bad early
84|bought|Chicken thighs|4|Alex|
86|used|Chicken thighs|4|Alex|
92|bought|Cheddar|3|Robin|
95|used|Cheddar|2|Robin|
98|wasted|Cheddar|1|Robin|Expired
104|bought|Coffee beans|3|Alex|
110|used|Coffee beans|3|Alex|
115|wasted|Baby spinach|2|Alex|Went bad early
120|bought|Beef mince|4|Robin|
122|used|Beef mince|3|Robin|
125|wasted|Beef mince|1|Robin|Expired
130|bought|Greek yoghurt|8|Alex|
136|used|Greek yoghurt|6|Kit|
140|wasted|Greek yoghurt|2|Alex|Expired
146|bought|Salmon fillets|4|Alex|
150|used|Salmon fillets|3|Alex|
152|wasted|Salmon fillets|1|Alex|Leftovers
''';

Json _event(String id, List<String> c) {
  final product = _product(c[2]);
  final quantity = int.parse(c[3]);
  final at = _day(-int.parse(c[0])).add(const Duration(hours: 8, minutes: 20));
  return {
    'id': id,
    'kind': c[1],
    'itemId': _itemId(product.name),
    'itemName': product.name,
    'group': product.group.name,
    'quantity': quantity,
    'unit': product.unit,
    'value': c[1] == 'opened' ? 0 : quantity * product.price,
    'at': (at.isAfter(_now) ? _now : at).toIso8601String(),
    'by': c[4],
    'reason': c[5],
  };
}

/// Empty for products that are no longer kept.
String _itemId(String name) {
  final index = _items
      .trim()
      .split('\n')
      .indexWhere((line) => line.startsWith('$name|'));
  return index < 0 ? '' : 'i${index + 1}';
}

Json _entry(
  String id,
  String name,
  int quantity,
  String unit,
  String group,
  int price,
  bool inCart,
) => {
  'id': id,
  'name': name,
  'quantity': quantity,
  'unit': unit,
  'group': group,
  'price': price,
  'itemId': null,
  'inCart': inCart,
  'skipped': false,
};
