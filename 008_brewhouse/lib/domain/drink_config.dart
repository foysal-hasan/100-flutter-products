import 'package:brewhouse/core/core.dart' show Equatable;

import 'menu_item.dart';

enum CupSize {
  small('Small', 0, 0.75),
  medium('Medium', 60, 1),
  large('Large', 110, 1.3);

  const CupSize(this.label, this.extra, this.strength);

  final String label;

  /// Cents.
  final int extra;

  /// Factor on caffeine and calories.
  final double strength;
}

enum Milk {
  whole('Whole', 0, 120, true),
  skimmed('Skimmed', 0, 70, true),
  oat('Oat', 50, 100, false),
  almond('Almond', 50, 45, false),
  none('No milk', 0, 0, false);

  const Milk(this.label, this.extra, this.kcal, this.isDairy);

  final String label;
  final int extra;
  final int kcal;
  final bool isDairy;
}

enum Syrup {
  none('None', 0),
  vanilla('Vanilla', 45),
  hazelnut('Hazelnut', 45),
  caramel('Burnt caramel', 45);

  const Syrup(this.label, this.extra);

  final String label;
  final int extra;
}

/// How a drink is made, independent of the drink itself.
class DrinkConfig extends Equatable {
  const DrinkConfig({
    this.size = CupSize.medium,
    this.milk = Milk.whole,
    this.syrup = Syrup.none,
    this.sugar = 0,
    this.extraShots = 0,
    this.decaf = false,
  });

  static const shotPrice = 80;
  static const maxShots = 2;
  static const maxSugar = 3;

  final CupSize size;
  final Milk milk;
  final Syrup syrup;

  /// Teaspoons.
  final int sugar;
  final int extraShots;
  final bool decaf;

  DrinkConfig copyWith({
    CupSize? size,
    Milk? milk,
    Syrup? syrup,
    int? sugar,
    int? extraShots,
    bool? decaf,
  }) => DrinkConfig(
    size: size ?? this.size,
    milk: milk ?? this.milk,
    syrup: syrup ?? this.syrup,
    sugar: sugar ?? this.sugar,
    extraShots: extraShots ?? this.extraShots,
    decaf: decaf ?? this.decaf,
  );

  @override
  List<Object?> get props => [size, milk, syrup, sugar, extraShots, decaf];
}

/// A menu item as the customer wants it.
class BagLine extends Equatable {
  const BagLine({
    required this.item,
    this.config = const DrinkConfig(),
    this.quantity = 1,
  });

  static const maxQuantity = 12;
  static const _shotCaffeine = 65;

  final MenuItem item;
  final DrinkConfig config;
  final int quantity;

  /// Cents.
  int get unitPrice => !item.isDrink
      ? item.price
      : item.price +
            config.size.extra +
            (item.takesMilk ? config.milk.extra : 0) +
            config.syrup.extra +
            config.extraShots * DrinkConfig.shotPrice;

  int get total => unitPrice * quantity;

  /// Milligrams per cup. Decaf keeps about 3%.
  int get caffeine {
    if (!item.isDrink) return 0;
    final full =
        item.caffeine * config.size.strength +
        config.extraShots * _shotCaffeine;
    return (config.decaf ? full * 0.03 : full).round();
  }

  int get kcal => !item.isDrink
      ? item.kcal
      : ((item.kcal + (item.takesMilk ? config.milk.kcal : 0)) *
                    config.size.strength +
                (config.syrup == Syrup.none ? 0 : 45) +
                config.sugar * 16)
            .round();

  bool get isDairyFree => item.isDrink
      ? !item.takesMilk || !config.milk.isDairy
      : !item.containsDairy;

  String get summary => !item.isDrink
      ? item.note
      : [
          config.size.label,
          if (item.takesMilk) config.milk.label,
          if (config.syrup != Syrup.none) config.syrup.label,
          if (config.sugar > 0) '${config.sugar} sugar',
          if (config.extraShots > 0)
            config.extraShots == 1
                ? 'extra shot'
                : '${config.extraShots} extra shots',
          if (config.decaf) 'decaf',
        ].join(', ');

  bool isSameAs(BagLine other) =>
      item.id == other.item.id && (!item.isDrink || config == other.config);

  BagLine copyWith({DrinkConfig? config, int? quantity}) => BagLine(
    item: item,
    config: config ?? this.config,
    quantity: quantity ?? this.quantity,
  );

  @override
  List<Object?> get props => [item, config, quantity];
}

extension BagRules on List<BagLine> {
  int get cups =>
      where((l) => l.item.isDrink).fold(0, (sum, l) => sum + l.quantity);
  int get count => fold(0, (sum, l) => sum + l.quantity);
  int get subtotal => fold(0, (sum, l) => sum + l.total);

  /// Adds [line], merging with an identical one.
  List<BagLine> plus(BagLine line) {
    final index = indexWhere((l) => l.isSameAs(line));
    if (index < 0) return [...this, line];
    return [...this]
      ..[index] = this[index].copyWith(
        quantity: (this[index].quantity + line.quantity).clamp(
          1,
          BagLine.maxQuantity,
        ),
      );
  }

  /// Changes the quantity of a line; zero removes it.
  List<BagLine> withQuantity(int index, int quantity) => quantity <= 0
      ? ([...this]..removeAt(index))
      : ([...this]
          ..[index] = this[index].copyWith(
            quantity: quantity.clamp(1, BagLine.maxQuantity),
          ));

  /// Replaces a line after editing, merging when it now equals another.
  List<BagLine> withLine(int index, BagLine line) {
    final rest = [...this]..removeAt(index);
    return rest.any((l) => l.isSameAs(line))
        ? rest.plus(line)
        : (rest..insert(index, line));
  }
}
