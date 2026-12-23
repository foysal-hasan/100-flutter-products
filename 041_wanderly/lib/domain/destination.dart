import 'package:wanderly/core/core.dart';

import 'trip.dart';

/// A sight, restaurant or shop inside a [Destination].
class Place extends Equatable {
  const Place({
    required this.name,
    required this.kind,
    required this.about,
    required this.duration,
    required this.cost,
  });

  final String name;
  final ActivityKind kind;
  final String about;

  /// Suggested visit length in minutes.
  final int duration;

  /// Typical price per person in US dollars.
  final double cost;

  @override
  List<Object?> get props => [name, kind, about, duration, cost];
}

class Destination extends Entity {
  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.style,
    required this.about,
    required this.dailyCost,
    required this.color,
    this.bestMonths = const [],
    this.currency = 'USD',
    this.language = 'English',
    this.tip = '',
    this.saved = false,
    this.places = const [],
  });

  @override
  final String id;
  final String name;
  final String country;
  final String style;
  final String about;

  /// Typical daily spend in US dollars.
  final double dailyCost;
  final int color;

  /// Calendar months, 1 to 12, with the best conditions.
  final List<int> bestMonths;
  final String currency;
  final String language;
  final String tip;
  final bool saved;
  final List<Place> places;

  String get fullName => '$name, $country';

  bool isGoodIn(DateTime date) => bestMonths.contains(date.month);

  Destination withSaved({required bool saved}) => Destination(
    id: id,
    name: name,
    country: country,
    style: style,
    about: about,
    dailyCost: dailyCost,
    color: color,
    bestMonths: bestMonths,
    currency: currency,
    language: language,
    tip: tip,
    saved: saved,
    places: places,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    country,
    style,
    about,
    dailyCost,
    color,
    bestMonths,
    currency,
    language,
    tip,
    saved,
    places,
  ];
}

enum DestinationSort { recommended, cheapest, name }

/// Explore query. [month] keeps places that are at their best in that month.
class DestinationFilter extends Equatable {
  const DestinationFilter({
    this.query = '',
    this.style = 'All',
    this.savedOnly = false,
    this.month,
    this.maxDaily,
    this.sort = DestinationSort.recommended,
  });

  final String query;
  final String style;
  final bool savedOnly;
  final int? month;
  final double? maxDaily;
  final DestinationSort sort;

  int get activeCount =>
      (month == null ? 0 : 1) +
      (maxDaily == null ? 0 : 1) +
      (sort == DestinationSort.recommended ? 0 : 1);

  bool get isDefault => this == const DestinationFilter();

  DestinationFilter copyWith({String? query, String? style, bool? savedOnly}) =>
      DestinationFilter(
        query: query ?? this.query,
        style: style ?? this.style,
        savedOnly: savedOnly ?? this.savedOnly,
        month: month,
        maxDaily: maxDaily,
        sort: sort,
      );

  List<Destination> apply(List<Destination> all) {
    final needle = query.trim().toLowerCase();
    final found = all
        .where(
          (d) =>
              (style == 'All' || d.style == style) &&
              (!savedOnly || d.saved) &&
              (month == null || d.bestMonths.contains(month)) &&
              (maxDaily == null || d.dailyCost <= maxDaily!) &&
              (needle.isEmpty ||
                  d.fullName.toLowerCase().contains(needle) ||
                  d.places.any((p) => p.name.toLowerCase().contains(needle))),
        )
        .toList();
    switch (sort) {
      case DestinationSort.recommended:
        break;
      case DestinationSort.cheapest:
        found.sort((a, b) => a.dailyCost.compareTo(b.dailyCost));
      case DestinationSort.name:
        found.sort((a, b) => a.name.compareTo(b.name));
    }
    return found;
  }

  @override
  List<Object?> get props => [query, style, savedOnly, month, maxDaily, sort];
}
