import 'package:plantora/core/core.dart';

import 'product.dart';

enum CareLevel {
  easy('Easy'),
  moderate('Moderate'),
  expert('Expert');

  const CareLevel(this.label);

  final String label;
}

/// Growth habit, used to draw the plant.
enum PlantForm {
  split,
  blade,
  tree,
  fern,
  trailing,
  round,
  rosette,
  palm,
  lily,
}

enum PotSize {
  small('Small', 1, 12),
  medium('Medium', 1.4, 17),
  large('Large', 1.9, 24);

  const PotSize(this.label, this.factor, this.centimetres);

  final String label;
  final double factor;
  final int centimetres;
}

/// A species in the catalogue.
class Plant extends Product {
  const Plant({
    required this.id,
    required this.name,
    required this.latin,
    required this.care,
    required this.form,
    required this.price,
    required this.light,
    required this.waterDays,
    required this.feedDays,
    required this.humidity,
    required this.petSafe,
    required this.potColor,
    required this.description,
    required this.tip,
    required this.stock,
  });

  @override
  final String id;
  @override
  final String name;
  final String latin;
  final CareLevel care;
  final PlantForm form;
  @override
  final double price;

  /// Need for light, from 1 (low) to 3 (high).
  final int light;

  /// Days between waterings in spring, in the light the plant likes.
  final int waterDays;

  /// Days between feeds while the plant grows.
  final int feedDays;

  /// Need for humidity, from 1 (low) to 3 (high).
  final int humidity;
  final bool petSafe;
  final int potColor;
  @override
  final String description;
  final String tip;
  @override
  final int stock;

  String get lightLabel => switch (light) {
    1 => 'Low light is fine',
    2 => 'Bright, indirect',
    _ => 'Direct sun',
  };

  String get waterLabel =>
      waterDays == 7 ? 'Every week' : 'Every $waterDays days';

  /// Water need from 1 (rarely) to 3 (often).
  int get waterNeed => waterDays <= 5
      ? 3
      : waterDays <= 10
      ? 2
      : 1;

  String get humidityLabel => switch (humidity) {
    1 => 'Dry air is fine',
    2 => 'Average room',
    _ => 'Loves humidity',
  };

  double priceFor(PotSize size) => (price * size.factor).roundToDouble();

  Plant withStock(int stock) => Plant(
    id: id,
    name: name,
    latin: latin,
    care: care,
    form: form,
    price: price,
    light: light,
    waterDays: waterDays,
    feedDays: feedDays,
    humidity: humidity,
    petSafe: petSafe,
    potColor: potColor,
    description: description,
    tip: tip,
    stock: stock,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    latin,
    care,
    form,
    price,
    light,
    waterDays,
    feedDays,
    humidity,
    petSafe,
    potColor,
    description,
    tip,
    stock,
  ];
}

enum PlantSort {
  easiest('Easiest first'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  name('Name');

  const PlantSort(this.label);

  final String label;
}

class PlantFilter extends Equatable {
  const PlantFilter({
    this.query = '',
    this.care,
    this.light,
    this.petSafeOnly = false,
    this.maxPrice = priceCeiling,
    this.sort = PlantSort.easiest,
  });

  static const priceCeiling = 80.0;

  final String query;
  final CareLevel? care;

  /// Light level available at home; plants must not need more.
  final int? light;
  final bool petSafeOnly;
  final double maxPrice;
  final PlantSort sort;

  /// Filters set in the sheet; care level has its own chips.
  int get activeCount =>
      (light == null ? 0 : 1) +
      (petSafeOnly ? 1 : 0) +
      (maxPrice < priceCeiling ? 1 : 0) +
      (sort == PlantSort.easiest ? 0 : 1);

  PlantFilter copyWith({
    String? query,
    CareLevel? Function()? care,
    int? Function()? light,
    bool? petSafeOnly,
    double? maxPrice,
    PlantSort? sort,
  }) => PlantFilter(
    query: query ?? this.query,
    care: care == null ? this.care : care(),
    light: light == null ? this.light : light(),
    petSafeOnly: petSafeOnly ?? this.petSafeOnly,
    maxPrice: maxPrice ?? this.maxPrice,
    sort: sort ?? this.sort,
  );

  bool matches(Plant plant) {
    final term = query.trim().toLowerCase();
    return (care == null || plant.care == care) &&
        (light == null || plant.light <= light!) &&
        (!petSafeOnly || plant.petSafe) &&
        plant.price <= maxPrice &&
        (plant.name.toLowerCase().contains(term) ||
            plant.latin.toLowerCase().contains(term));
  }

  List<Plant> apply(List<Plant> plants) =>
      plants.where(matches).toList()..sort((a, b) {
        final order = switch (sort) {
          PlantSort.easiest => a.care.index.compareTo(b.care.index),
          PlantSort.priceLow => a.price.compareTo(b.price),
          PlantSort.priceHigh => b.price.compareTo(a.price),
          PlantSort.name => 0,
        };
        return order != 0 ? order : a.name.compareTo(b.name);
      });

  @override
  List<Object?> get props => [query, care, light, petSafeOnly, maxPrice, sort];
}
