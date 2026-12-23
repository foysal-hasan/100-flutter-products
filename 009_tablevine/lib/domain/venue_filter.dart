import 'package:tablevine/core/core.dart' show Equatable;

import 'venue.dart';

enum VenueSort {
  recommended('Recommended'),
  rating('Highest rated'),
  priceLow('Price, low to high'),
  priceHigh('Price, high to low');

  const VenueSort(this.label);

  final String label;
}

class VenueFilter extends Equatable {
  const VenueFilter({
    this.query = '',
    this.area,
    this.cuisines = const {},
    this.maxPrice = 4,
    this.outdoorOnly = false,
    this.noDeposit = false,
    this.sort = VenueSort.recommended,
  });

  final String query;
  final String? area;
  final Set<String> cuisines;
  final int maxPrice;
  final bool outdoorOnly;
  final bool noDeposit;
  final VenueSort sort;

  int get activeCount =>
      cuisines.length +
      (maxPrice == 4 ? 0 : 1) +
      (outdoorOnly ? 1 : 0) +
      (noDeposit ? 1 : 0) +
      (sort == VenueSort.recommended ? 0 : 1);

  bool matches(Venue v) {
    final q = query.trim().toLowerCase();
    return (q.isEmpty ||
            '${v.name} ${v.cuisine} ${v.area}'.toLowerCase().contains(q) ||
            v.menu.any((m) => m.name.toLowerCase().contains(q))) &&
        (area == null || v.area == area) &&
        (cuisines.isEmpty || cuisines.contains(v.cuisine)) &&
        v.priceLevel <= maxPrice &&
        (!outdoorOnly || v.hasOutdoor) &&
        (!noDeposit || v.depositPerGuest == 0);
  }

  List<Venue> apply(List<Venue> venues) =>
      venues.where(matches).toList()..sort((a, b) {
        final order = switch (sort) {
          VenueSort.recommended => 0,
          VenueSort.rating => b.rating.compareTo(a.rating),
          VenueSort.priceLow => a.priceLevel.compareTo(b.priceLevel),
          VenueSort.priceHigh => b.priceLevel.compareTo(a.priceLevel),
        };
        if (order != 0) return order;
        final score = (b.rating * b.reviewCount.clamp(1, 900)).compareTo(
          a.rating * a.reviewCount.clamp(1, 900),
        );
        return score != 0 ? score : a.name.compareTo(b.name);
      });

  VenueFilter copyWith({
    String? query,
    String? Function()? area,
    Set<String>? cuisines,
    int? maxPrice,
    bool? outdoorOnly,
    bool? noDeposit,
    VenueSort? sort,
  }) => VenueFilter(
    query: query ?? this.query,
    area: area == null ? this.area : area(),
    cuisines: cuisines ?? this.cuisines,
    maxPrice: maxPrice ?? this.maxPrice,
    outdoorOnly: outdoorOnly ?? this.outdoorOnly,
    noDeposit: noDeposit ?? this.noDeposit,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    query,
    area,
    cuisines,
    maxPrice,
    outdoorOnly,
    noDeposit,
    sort,
  ];
}
