import 'package:forkful/core/core.dart' show Equatable;

import 'restaurant.dart';

enum RestaurantSort {
  recommended('Recommended'),
  rating('Top rated'),
  fastest('Fastest'),
  nearest('Nearest'),
  deliveryFee('Lowest delivery fee');

  const RestaurantSort(this.label);

  final String label;
}

/// Search text, facets and ordering of the restaurant list.
class RestaurantFilter extends Equatable {
  const RestaurantFilter({
    this.query = '',
    this.cuisine,
    this.sort = RestaurantSort.recommended,
    this.maxPriceTier = 3,
    this.maxMinutes,
    this.openNow = false,
    this.diet,
  });

  final String query;
  final String? cuisine;
  final RestaurantSort sort;
  final int maxPriceTier;
  final int? maxMinutes;
  final bool openNow;
  final Diet? diet;

  /// Number of facets changed in the filter sheet.
  int get activeCount =>
      (sort == RestaurantSort.recommended ? 0 : 1) +
      (maxPriceTier == 3 ? 0 : 1) +
      (maxMinutes == null ? 0 : 1) +
      (openNow ? 1 : 0) +
      (diet == null ? 0 : 1);

  bool matches(Restaurant r, DateTime now) {
    final q = query.trim().toLowerCase();
    return (cuisine == null || r.cuisine == cuisine) &&
        r.priceTier <= maxPriceTier &&
        (maxMinutes == null || r.minutes <= maxMinutes!) &&
        (!openNow || r.isOpenAt(now)) &&
        (diet == null || r.menu.any((d) => d.suits(diet))) &&
        (q.isEmpty ||
            r.name.toLowerCase().contains(q) ||
            r.cuisine.toLowerCase().contains(q) ||
            matchingDishes(r).isNotEmpty);
  }

  List<Dish> matchingDishes(Restaurant r) {
    final q = query.trim().toLowerCase();
    return q.isEmpty
        ? const []
        : r.menu
              .where(
                (d) =>
                    d.suits(diet) &&
                    (d.name.toLowerCase().contains(q) ||
                        d.section.toLowerCase().contains(q)),
              )
              .toList();
  }

  /// Filters and sorts. Closed kitchens always come after open ones.
  List<Restaurant> apply(List<Restaurant> all, DateTime now) =>
      all.where((r) => matches(r, now)).toList()..sort((a, b) {
        final open = (a.isOpenAt(now) ? 0 : 1) - (b.isOpenAt(now) ? 0 : 1);
        if (open != 0) return open;
        final order = switch (sort) {
          RestaurantSort.recommended => _score(b).compareTo(_score(a)),
          RestaurantSort.rating => b.rating.compareTo(a.rating),
          RestaurantSort.fastest => a.minutes.compareTo(b.minutes),
          RestaurantSort.nearest => a.distanceKm.compareTo(b.distanceKm),
          RestaurantSort.deliveryFee => a.deliveryFee.compareTo(b.deliveryFee),
        };
        return order != 0 ? order : a.name.compareTo(b.name);
      });

  static double _score(Restaurant r) =>
      r.rating * 10 - r.minutes * 0.25 - r.distanceKm;

  RestaurantFilter copyWith({
    String? query,
    String? Function()? cuisine,
    RestaurantSort? sort,
    int? maxPriceTier,
    int? Function()? maxMinutes,
    bool? openNow,
    Diet? Function()? diet,
  }) => RestaurantFilter(
    query: query ?? this.query,
    cuisine: cuisine == null ? this.cuisine : cuisine(),
    sort: sort ?? this.sort,
    maxPriceTier: maxPriceTier ?? this.maxPriceTier,
    maxMinutes: maxMinutes == null ? this.maxMinutes : maxMinutes(),
    openNow: openNow ?? this.openNow,
    diet: diet == null ? this.diet : diet(),
  );

  @override
  List<Object?> get props => [
    query,
    cuisine,
    sort,
    maxPriceTier,
    maxMinutes,
    openNow,
    diet,
  ];
}
