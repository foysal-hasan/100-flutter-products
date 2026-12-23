import 'package:stayza/core/core.dart';

import 'availability.dart';
import 'booking.dart';
import 'listing.dart';
import 'pricing.dart';
import 'review.dart';

enum StaySort { recommended, cheapest, topRated }

class StayFilter extends Equatable {
  const StayFilter({
    this.query = '',
    this.type = 'All',
    this.maxPrice = ceiling,
    this.guests = 1,
    this.amenities = const {},
    this.bedrooms = 0,
    this.pets = false,
    this.freeCancellation = false,
    this.dates,
    this.sort = StaySort.recommended,
  });

  static const ceiling = 500.0;

  final String query;
  final String type;
  final double maxPrice;
  final int guests;
  final Set<String> amenities;

  /// Fewest bedrooms; zero means any.
  final int bedrooms;
  final bool pets;

  /// Hides homes with the strict policy.
  final bool freeCancellation;
  final DateSpan? dates;
  final StaySort sort;

  /// Filters set in the filter sheet; the search itself does not count.
  int get activeCount =>
      (maxPrice < ceiling ? 1 : 0) +
      (bedrooms > 0 ? 1 : 0) +
      (pets ? 1 : 0) +
      (freeCancellation ? 1 : 0) +
      (sort != StaySort.recommended ? 1 : 0) +
      amenities.length;

  bool matches(Listing l) =>
      '${l.title} ${l.place}'.toLowerCase().contains(
        query.trim().toLowerCase(),
      ) &&
      (type == 'All' || l.type == type) &&
      l.nightly <= (maxPrice >= ceiling ? double.infinity : maxPrice) &&
      l.guests >= guests &&
      l.bedrooms >= bedrooms &&
      (!pets || l.petsAllowed) &&
      (!freeCancellation || l.policy != CancelPolicy.strict) &&
      amenities.every(l.amenities.contains);

  StayFilter copyWith({
    String? type,
    double? maxPrice,
    Set<String>? amenities,
    int? bedrooms,
    bool? pets,
    bool? freeCancellation,
    StaySort? sort,
  }) => StayFilter(
    query: query,
    type: type ?? this.type,
    maxPrice: maxPrice ?? this.maxPrice,
    guests: guests,
    amenities: amenities ?? this.amenities,
    bedrooms: bedrooms ?? this.bedrooms,
    pets: pets ?? this.pets,
    freeCancellation: freeCancellation ?? this.freeCancellation,
    dates: dates,
    sort: sort ?? this.sort,
  );

  /// Replaces where, when and who, and keeps the other filters.
  StayFilter withSearch({
    required String query,
    required int guests,
    required DateSpan? dates,
  }) => StayFilter(
    query: query,
    type: type,
    maxPrice: maxPrice,
    guests: guests,
    amenities: amenities,
    bedrooms: bedrooms,
    pets: pets,
    freeCancellation: freeCancellation,
    dates: dates,
    sort: sort,
  );

  @override
  List<Object?> get props => [
    query, type, maxPrice, guests, amenities, bedrooms, pets, //
    freeCancellation, dates, sort,
  ];
}

/// Homes that match [filter] and are free on its dates, in its order.
List<Listing> searchStays(
  List<Listing> listings,
  StayFilter filter, {
  required List<Booking> bookings,
  required List<Review> reviews,
}) {
  final dates = filter.dates;
  final found = listings
      .where(
        (l) =>
            filter.matches(l) &&
            (dates == null ||
                (dates.nights >= l.minNights &&
                    isFree(takenSpans(l, bookings), dates))),
      )
      .toList();
  switch (filter.sort) {
    case StaySort.recommended:
      break;
    case StaySort.cheapest:
      double price(Listing l) => dates == null
          ? l.nightly
          : StayQuote(listing: l, nights: dates.nights).total;
      found.sort((a, b) => price(a).compareTo(price(b)));
    case StaySort.topRated:
      final rating = {
        for (final l in found) l.id: RatingSummary.of(l.id, reviews).average,
      };
      found.sort((a, b) => rating[b.id]!.compareTo(rating[a.id]!));
  }
  return found;
}
