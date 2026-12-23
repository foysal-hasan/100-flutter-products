import 'pantry_item.dart';
import 'storage_spot.dart';

/// Sensible defaults for common products, so adding one takes two taps.
class Product {
  const Product(
    this.name,
    this.group,
    this.art,
    this.unit,
    this.kind,
    this.shelfDays,
    this.price, [
    this.openDays,
  ]);

  final String name;
  final FoodGroup group;
  final String art;
  final String unit;
  final SpotKind kind;
  final int shelfDays;

  /// Cents per unit.
  final int price;
  final int? openDays;
}

/// `name|group|artwork|unit|storage|shelf days|cents|days once open`.
const _table = '''
Whole milk|dairy|milk|bottles|fridge|9|165|4
Oat milk|dairy|milk|cartons|cupboard|180|220|5
Greek yoghurt|dairy|pot|pots|fridge|18|140|4
Eggs|dairy|eggs|eggs|fridge|24|35|
Butter|dairy|butter|packs|fridge|60|280|30
Cheddar|dairy|cheese|blocks|fridge|40|420|14
Feta|dairy|cheese|packs|fridge|45|250|5
Chicken thighs|meat|meat|packs|fridge|3|560|
Beef mince|meat|meat|packs|fridge|3|490|
Salmon fillets|meat|fish|packs|fridge|2|780|
Bananas|produce|banana|pcs|counter|6|30|
Apples|produce|apple|pcs|counter|28|45|
Lemons|produce|lemon|pcs|fridge|25|40|
Tomatoes|produce|tomato|pcs|counter|7|45|
Carrots|produce|carrot|bags|fridge|25|120|
Baby spinach|produce|leaves|bags|fridge|5|180|2
Salad leaves|produce|leaves|bags|fridge|5|160|2
Onions|produce|onion|pcs|cupboard|40|25|
Sourdough|bakery|bread|loaves|counter|4|390|
Tortillas|bakery|pack|packs|cupboard|30|210|4
Basmati rice|dryGoods|bag|kg|cupboard|540|340|
Penne|dryGoods|pasta|packs|cupboard|700|150|
Rolled oats|dryGoods|bag|packs|cupboard|300|190|
Plain flour|dryGoods|bag|kg|cupboard|300|120|
Chickpeas|tins|tin|tins|cupboard|900|85|3
Chopped tomatoes|tins|tin|tins|cupboard|800|95|3
Peanut butter|tins|jar|jars|cupboard|300|330|90
Garden peas|frozen|frozen|bags|freezer|400|210|
Frozen berries|frozen|frozen|bags|freezer|400|340|
Smoked paprika|spices|jar|jars|cupboard|720|260|
Coffee beans|drinks|bag|bags|cupboard|240|950|30
Orange juice|drinks|juice|cartons|fridge|20|290|4
Dish soap|household|soap|bottles|cupboard|1500|230|
Kitchen roll|household|roll|rolls|cupboard|3000|110|
''';

final List<Product> catalog = [
  for (final line in _table.trim().split('\n')) _parse(line.split('|')),
];

Product _parse(List<String> c) => Product(
  c[0],
  FoodGroup.values.byName(c[1]),
  c[2],
  c[3],
  SpotKind.values.byName(c[4]),
  int.parse(c[5]),
  int.parse(c[6]),
  int.tryParse(c[7]),
);
