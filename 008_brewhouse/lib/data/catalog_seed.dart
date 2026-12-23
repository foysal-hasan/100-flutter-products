import 'package:brewhouse/core/core.dart';

/// `id|name|category|cents|colour|art|caffeine mg|kcal|flags|note|description`.
/// Flags: m takes milk, d contains dairy, s seasonal.
const _menu = '''
flat|Flat White|Espresso|360|9C6B4A|flat|130|5|m|Velvety, double ristretto|Two short ristretto shots under a thin layer of silky milk. Our most ordered cup since the first week.
cortado|Cortado|Espresso|320|7B4B33|cortado|130|5|m|Equal parts, no fuss|Espresso cut with the same amount of warm milk. Small, balanced and gone in four sips.
cardamom|Cardamom Latte|Espresso|430|B98B5E|latte|130|45|m|Green cardamom and honey|We crack the pods each morning and steep them with honey. Floral, warm and not too sweet.
mocha|Dark Mocha|Espresso|450|4A2C22|mocha|140|130|m|70% cocoa, less sweet|Melted dark chocolate, espresso and milk. Tastes like a serious pudding.
gingerbread|Gingerbread Latte|Espresso|470|A8632F|latte|130|95|ms|Treacle, ginger and orange|A winter cup with house-made ginger syrup and a curl of orange. Here until January.
americano|Long Black|Espresso|300|3B2A25|black|130|5||Hot water, two shots|The crema stays on top because the water goes in first.
coldbrew|Slow Drip Cold Brew|Iced|410|3B2A25|coldbrew|200|5||Steeped for 18 hours|Slow, smooth and strong. Careful, it does not taste like as much coffee as it is.
maple|Iced Maple Latte|Iced|460|C08A4B|icedlatte|130|70|m|Amber maple over ice|Dark maple syrup, cold milk and two shots poured over the top.
tonic|Espresso Tonic|Iced|420|B5662F|tonic|130|60||Bright, bitter, sparkling|Espresso over tonic and ice with a slice of orange. Stir once, then stop.
filter|Guest Filter|Filter|340|80424A|black|150|2||Washed lot, notes of plum|This month: a washed coffee from a small hillside farm. Plum, black tea and brown sugar.
batch|House Batch|Filter|280|5E4434|black|140|2||Chocolate and hazelnut|Brewed every half hour. Reliable, round and the best value on the board.
matcha|Kiln Matcha|Tea|440|6F9147|matcha|60|10|m|Stone ground, grassy|Whisked by hand with a little water before the milk goes in.
chai|Smoked Chai|Tea|390|A8572E|chai|45|60|m|Black tea and warm spice|Assam simmered with cinnamon, clove and a hint of smoked pepper.
mint|Fresh Mint Tea|Tea|290|5B9A6B|mint|0|0||A whole handful of leaves|Just mint and hot water. No caffeine, no argument.
croissant|Butter Croissant|Bakery|320|D9A05B|croissant|0|290|d|Laminated for three days|Twenty-seven layers, baked at six. Best before ten.
bun|Cardamom Bun|Bakery|380|C98B45|bun|0|340|d|Sticky, knotted, still warm|Swedish-style knots brushed with syrup and pearl sugar.
banana|Banana Bread|Bakery|350|B0803C|slice|0|310||Toasted, vegan|Very ripe bananas, walnuts and a short time on the grill.
cookie|Rye Chocolate Cookie|Bakery|290|6B4630|cookie|0|330|d|Dark rye and sea salt|Crisp edge, soft middle, too much chocolate.
toastie|Three Cheese Toastie|Bakery|650|E0A640|toastie|0|520|d|Sourdough and mustard|Cheddar, gruyere and a bit of blue, pressed until it gives in.
''';

/// Store ids that ran out of an item today.
const _soldOut = {
  'bun': ['s2'],
  'croissant': ['s4'],
};

final List<Json> menuSeed = [
  for (final line in _menu.trim().split('\n')) _item(line.split('|')),
];

Json _item(List<String> c) => {
  'id': c[0],
  'name': c[1],
  'category': c[2],
  'price': int.parse(c[3]),
  'color': int.parse('FF${c[4]}', radix: 16),
  'art': c[5],
  'caffeine': int.parse(c[6]),
  'kcal': int.parse(c[7]),
  'takesMilk': c[8].contains('m'),
  'containsDairy': c[8].contains('d'),
  'isSeasonal': c[8].contains('s'),
  'note': c[9],
  'description': c[10],
  'soldOutAt': _soldOut[c[0]] ?? const <String>[],
};

final List<Json> storeSeed = [
  _store(
    's1',
    'Canal Yard',
    '12 Towpath Lane',
    0.4,
    (7, 19),
    (8, 18),
    2,
    0xFF6F4E37,
    0.42,
    0.56,
    'The first Brewhouse, in an old boat workshop. Roastery at the back, sun at the front until noon.',
    ['Roastery', 'Outdoor seats', 'Wi-Fi', 'Dogs welcome'],
  ),
  _store(
    's2',
    'Mill Street',
    '88 Mill Street',
    0.9,
    (7, 18),
    (9, 17),
    6,
    0xFFB5662F,
    0.7,
    0.34,
    'Busy, bright and quick. Two machines, so the queue moves faster than it looks.',
    ['Wi-Fi', 'Laptop tables', 'Step-free'],
  ),
  _store(
    's3',
    'North Arcade',
    'Unit 5, North Arcade',
    1.6,
    (8, 20),
    (9, 20),
    1,
    0xFF4F7A6B,
    0.28,
    0.2,
    'Tucked under the glass roof. The quietest corner table in the city is number four.',
    ['Quiet room', 'Step-free', 'Baby changing'],
  ),
  _store(
    's4',
    'Station Kiosk',
    'Platform 2, Central Station',
    2.1,
    (6, 22),
    (7, 22),
    4,
    0xFF3F5F8A,
    0.84,
    0.72,
    'A hatch, a machine and very fast hands. Order from the train.',
    ['Open late', 'Takeaway only'],
  ),
  _store(
    's5',
    'Garden House',
    '3 Botanic Walk',
    3.4,
    (9, 17),
    (9, 18),
    0,
    0xFF6B8E4E,
    0.14,
    0.8,
    'A greenhouse full of ferns and slow filter coffee. Closed on winter evenings.',
    ['Outdoor seats', 'Dogs welcome', 'Brew classes'],
  ),
];

Json _store(
  String id,
  String name,
  String street,
  double km,
  (int, int) weekday,
  (int, int) weekend,
  int queue,
  int color,
  double x,
  double y,
  String about,
  List<String> amenities,
) => {
  'id': id,
  'name': name,
  'street': street,
  'about': about,
  'distanceKm': km,
  'weekdayOpens': weekday.$1 * 60,
  'weekdayCloses': weekday.$2 * 60,
  'weekendOpens': weekend.$1 * 60,
  'weekendCloses': weekend.$2 * 60,
  'queue': queue,
  'amenities': amenities,
  'color': color,
  'mapX': x,
  'mapY': y,
};
