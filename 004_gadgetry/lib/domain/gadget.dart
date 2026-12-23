import 'package:gadgetry/core/core.dart';

/// Shape of the product, used to draw it.
enum GadgetKind {
  phone,
  fold,
  laptop,
  headphones,
  buds,
  speaker,
  watch,
  band,
  camera,
  actionCam,
  charger,
  hub,
  sleeve,
  powerBank,
}

/// What shoppers care about. Specs feed one trait each.
enum Trait {
  performance('Speed'),
  battery('Battery'),
  screen('Picture and sound'),
  portability('Light weight'),
  value('Low price');

  const Trait(this.label);

  final String label;
}

class Spec extends Equatable {
  const Spec({
    required this.label,
    required this.value,
    this.amount,
    this.trait,
    this.isLowerBetter = false,
  });

  final String label;
  final String value;

  /// Comparable number behind [value], when there is one.
  final double? amount;
  final Trait? trait;
  final bool isLowerBetter;

  @override
  List<Object?> get props => [label, value, amount, trait, isLowerBetter];
}

class Configuration extends Equatable {
  const Configuration({required this.label, required this.surcharge});

  final String label;
  final double surcharge;

  @override
  List<Object?> get props => [label, surcharge];
}

class PricePoint extends Equatable {
  const PricePoint(this.since, this.price);

  /// The price applied from this moment on.
  final DateTime since;
  final double price;

  @override
  List<Object?> get props => [since, price];
}

class Gadget extends Entity {
  const Gadget({
    required this.id,
    required this.name,
    required this.category,
    required this.kind,
    required this.color,
    required this.summary,
    required this.specs,
    required this.prices,
    required this.stock,
    this.configurations = const [],
    this.worksWith = const [],
    this.inTheBox = const [],
  });

  static const accessories = 'Accessories';

  @override
  final String id;
  final String name;
  final String category;
  final GadgetKind kind;
  final int color;
  final String summary;
  final List<Spec> specs;

  /// Oldest first; the last entry is the current price.
  final List<PricePoint> prices;
  final int stock;
  final List<Configuration> configurations;

  /// For accessories: ids of the gadgets it fits.
  final List<String> worksWith;
  final List<String> inTheBox;

  double get price => prices.last.price;

  bool get isAccessory => category == accessories;

  double get lowestPrice =>
      prices.map((p) => p.price).reduce((a, b) => a < b ? a : b);

  double get highestPrice =>
      prices.map((p) => p.price).reduce((a, b) => a > b ? a : b);

  /// Price on [day], or the first known price for earlier days.
  double priceOn(DateTime day) => prices
      .lastWhere((p) => !p.since.isAfter(day), orElse: () => prices.first)
      .price;

  Gadget withStock(int stock) => Gadget(
    id: id,
    name: name,
    category: category,
    kind: kind,
    color: color,
    summary: summary,
    specs: specs,
    prices: prices,
    stock: stock,
    configurations: configurations,
    worksWith: worksWith,
    inTheBox: inTheBox,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    kind,
    color,
    summary,
    specs,
    prices,
    stock,
    configurations,
    worksWith,
    inTheBox,
  ];
}

/// Asks to be told when a gadget costs [target] or less. The id is the gadget
/// id: one alert per product.
class PriceAlert extends Entity {
  const PriceAlert({
    required this.id,
    required this.target,
    required this.createdAt,
  });

  @override
  final String id;
  final double target;
  final DateTime createdAt;

  bool isReached(Gadget gadget) => gadget.price <= target;

  @override
  List<Object?> get props => [id, target, createdAt];
}
