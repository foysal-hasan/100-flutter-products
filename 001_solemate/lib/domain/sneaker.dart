import 'dart:math' as math;

import 'package:solemate/core/core.dart';

import 'shoe_size.dart';

/// Pairs of one size arriving at a known time.
class Restock extends Equatable {
  const Restock({required this.size, required this.at, required this.quantity});

  final int size;
  final DateTime at;
  final int quantity;

  @override
  List<Object?> get props => [size, at, quantity];
}

class Sneaker extends Entity {
  const Sneaker({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.colorValue,
    required this.accentValue,
    required this.stock,
    required this.description,
    this.colorway = '',
    this.previousPrice,
    this.reducedAt,
    this.fit = ShoeFit.trueToSize,
    this.weightGrams = 280,
    this.dropMm = 8,
    this.materials = '',
    this.restocks = const [],
    this.isDropOnly = false,
  });

  /// Every EU size the shop carries.
  static const allSizes = [39, 40, 41, 42, 43, 44, 45];

  @override
  final String id;
  final String name;
  final String brand;
  final String category;
  final String colorway;
  final double price;

  /// Price before a markdown, when the pair is reduced.
  final double? previousPrice;
  final DateTime? reducedAt;
  final int colorValue;
  final int accentValue;

  /// Pairs on hand by EU size, before scheduled [restocks].
  final Map<int, int> stock;
  final List<Restock> restocks;
  final String description;
  final ShoeFit fit;
  final int weightGrams;
  final int dropMm;
  final String materials;

  /// Sold through a drop only, never listed in the catalogue.
  final bool isDropOnly;

  bool get isReduced => previousPrice != null && previousPrice! > price;

  int availableAt(int size, DateTime now) => math.max(
    0,
    restocks
        .where((r) => r.size == size && !r.at.isAfter(now))
        .fold<int>(stock[size] ?? 0, (sum, r) => sum + r.quantity),
  );

  List<int> sizesAt(DateTime now) => [
    for (final size in allSizes)
      if (availableAt(size, now) > 0) size,
  ];

  /// Next known arrival of [size], or null when none is planned.
  Restock? nextRestock(int size, DateTime now) {
    final upcoming =
        restocks.where((r) => r.size == size && r.at.isAfter(now)).toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    return upcoming.firstOrNull;
  }

  /// Moves [delta] pairs of [size] into (positive) or out of the stock.
  Sneaker withStockChange(int size, int delta) => Sneaker(
    id: id,
    name: name,
    brand: brand,
    category: category,
    colorway: colorway,
    price: price,
    previousPrice: previousPrice,
    reducedAt: reducedAt,
    colorValue: colorValue,
    accentValue: accentValue,
    stock: {...stock, size: (stock[size] ?? 0) + delta},
    restocks: restocks,
    description: description,
    fit: fit,
    weightGrams: weightGrams,
    dropMm: dropMm,
    materials: materials,
    isDropOnly: isDropOnly,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    brand,
    category,
    colorway,
    price,
    previousPrice,
    reducedAt,
    colorValue,
    accentValue,
    stock,
    restocks,
    description,
    fit,
    weightGrams,
    dropMm,
    materials,
    isDropOnly,
  ];
}
