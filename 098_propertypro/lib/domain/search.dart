import 'package:propertypro/core/core.dart';

import 'property.dart';

enum HomeSort {
  newest('Newest'),
  cheapest('Lowest price'),
  priciest('Highest price'),
  value('Lowest price per area'),
  largest('Largest');

  const HomeSort(this.label);

  final String label;
}

/// Search criteria. Empty sets accept everything.
class HomeFilter extends Equatable {
  const HomeFilter({
    this.query = '',
    this.types = const {},
    this.areas = const {},
    this.features = const {},
    this.minPrice = lowest,
    this.maxPrice = highest,
    this.minBeds = 0,
    this.minBaths = 0,
    this.minSqft = 0,
    this.reducedOnly = false,
    this.sort = HomeSort.newest,
  });

  static const lowest = 200000;
  static const highest = 2000000;

  final String query;
  final Set<PropertyType> types;
  final Set<String> areas;
  final Set<String> features;
  final int minPrice;

  /// [highest] means no upper limit.
  final int maxPrice;
  final int minBeds;
  final int minBaths;
  final int minSqft;
  final bool reducedOnly;
  final HomeSort sort;

  int get ruleCount => [
    types.isNotEmpty,
    areas.isNotEmpty,
    features.isNotEmpty,
    minPrice > lowest || maxPrice < highest,
    minBeds > 0,
    minBaths > 0,
    minSqft > 0,
    reducedOnly,
  ].where((active) => active).length;

  bool matches(Property p) =>
      p.isPublic &&
      p.status != ListingStatus.sold &&
      (types.isEmpty || types.contains(p.type)) &&
      (areas.isEmpty || areas.contains(p.area)) &&
      features.every(p.features.contains) &&
      (minPrice <= lowest || p.price >= minPrice) &&
      (maxPrice >= highest || p.price <= maxPrice) &&
      p.beds >= minBeds &&
      p.baths >= minBaths &&
      p.sqft >= minSqft &&
      (!reducedOnly || p.lastDrop > 0) &&
      '${p.title} ${p.area} ${p.type.label}'.toLowerCase().contains(
        query.trim().toLowerCase(),
      );

  List<Property> apply(List<Property> homes) =>
      homes.where(matches).toList()..sort(
        (a, b) => switch (sort) {
          HomeSort.newest => b.listedAt.compareTo(a.listedAt),
          HomeSort.cheapest => a.price.compareTo(b.price),
          HomeSort.priciest => b.price.compareTo(a.price),
          HomeSort.value => a.pricePerSqft.compareTo(b.pricePerSqft),
          HomeSort.largest => b.sqft.compareTo(a.sqft),
        },
      );

  /// Readable criteria, for example `House · 3+ bed · up to $900K`.
  String get summary {
    final parts = [
      if (query.trim().isNotEmpty) '"${query.trim()}"',
      ...types.map((t) => t.label),
      ...areas,
      if (minBeds > 0) '$minBeds+ bed',
      if (minBaths > 0) '$minBaths+ bath',
      if (minPrice > lowest) 'from ${shortPrice(minPrice)}',
      if (maxPrice < highest) 'up to ${shortPrice(maxPrice)}',
      if (reducedOnly) 'reduced',
      ...features,
    ];
    return parts.isEmpty ? 'All homes' : parts.join(' · ');
  }

  HomeFilter copyWith({
    String? query,
    Set<PropertyType>? types,
    Set<String>? areas,
    Set<String>? features,
    int? minPrice,
    int? maxPrice,
    int? minBeds,
    int? minBaths,
    int? minSqft,
    bool? reducedOnly,
    HomeSort? sort,
  }) => HomeFilter(
    query: query ?? this.query,
    types: types ?? this.types,
    areas: areas ?? this.areas,
    features: features ?? this.features,
    minPrice: minPrice ?? this.minPrice,
    maxPrice: maxPrice ?? this.maxPrice,
    minBeds: minBeds ?? this.minBeds,
    minBaths: minBaths ?? this.minBaths,
    minSqft: minSqft ?? this.minSqft,
    reducedOnly: reducedOnly ?? this.reducedOnly,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    query,
    types,
    areas,
    features,
    minPrice,
    maxPrice,
    minBeds,
    minBaths,
    minSqft,
    reducedOnly,
    sort,
  ];
}

/// Stored criteria that report homes listed after [checkedAt].
class SavedSearch extends Entity {
  const SavedSearch({
    required this.id,
    required this.name,
    required this.filter,
    required this.checkedAt,
  });

  @override
  final String id;
  final String name;
  final HomeFilter filter;
  final DateTime checkedAt;

  List<Property> newMatches(List<Property> homes) => filter
      .apply(homes)
      .where((p) => p.isActive && p.listedAt.isAfter(checkedAt))
      .toList();

  SavedSearch checked(DateTime now) =>
      SavedSearch(id: id, name: name, filter: filter, checkedAt: now);

  @override
  List<Object?> get props => [id, name, filter, checkedAt];
}
