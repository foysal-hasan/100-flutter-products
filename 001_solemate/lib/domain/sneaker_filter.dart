import 'package:solemate/core/core.dart';

import 'sneaker.dart';

enum SneakerSort {
  popular('Top rated'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  name('Name');

  const SneakerSort(this.label);

  final String label;
}

class SneakerFilter extends Equatable {
  const SneakerFilter({
    this.query = '',
    this.category = 'All',
    this.brands = const {},
    this.size,
    this.maxPrice = priceCeiling,
    this.onlyReduced = false,
    this.sort = SneakerSort.popular,
  });

  static const priceCeiling = 250.0;

  final String query;
  final String category;
  final Set<String> brands;
  final int? size;
  final double maxPrice;
  final bool onlyReduced;
  final SneakerSort sort;

  int get activeCount =>
      (size == null ? 0 : 1) +
      (maxPrice < priceCeiling ? 1 : 0) +
      (onlyReduced ? 1 : 0) +
      brands.length +
      (sort == SneakerSort.popular ? 0 : 1);

  SneakerFilter copyWith({
    String? query,
    String? category,
    Set<String>? brands,
    int? Function()? size,
    double? maxPrice,
    bool? onlyReduced,
    SneakerSort? sort,
  }) => SneakerFilter(
    query: query ?? this.query,
    category: category ?? this.category,
    brands: brands ?? this.brands,
    size: size == null ? this.size : size(),
    maxPrice: maxPrice ?? this.maxPrice,
    onlyReduced: onlyReduced ?? this.onlyReduced,
    sort: sort ?? this.sort,
  );

  bool matches(Sneaker shoe, DateTime now) {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
    final text = '${shoe.name} ${shoe.brand} ${shoe.colorway} ${shoe.category}'
        .toLowerCase();
    return !shoe.isDropOnly &&
        (category == 'All' || shoe.category == category) &&
        (brands.isEmpty || brands.contains(shoe.brand)) &&
        (size == null || shoe.availableAt(size!, now) > 0) &&
        (!onlyReduced || shoe.isReduced) &&
        shoe.price <= maxPrice &&
        words.every(text.contains);
  }

  /// Matching shoes in the chosen order. [ratingOf] supplies review averages.
  List<Sneaker> apply(
    List<Sneaker> shoes, {
    required DateTime now,
    required double Function(String id) ratingOf,
  }) => shoes.where((shoe) => matches(shoe, now)).toList()
    ..sort((a, b) {
      final order = switch (sort) {
        SneakerSort.popular => ratingOf(b.id).compareTo(ratingOf(a.id)),
        SneakerSort.priceLow => a.price.compareTo(b.price),
        SneakerSort.priceHigh => b.price.compareTo(a.price),
        SneakerSort.name => 0,
      };
      return order != 0 ? order : a.name.compareTo(b.name);
    });

  @override
  List<Object?> get props => [
    query,
    category,
    brands,
    size,
    maxPrice,
    onlyReduced,
    sort,
  ];
}
