import 'package:campnest/core/core.dart';

import 'site.dart';
import 'stay.dart';

enum SiteSort {
  rating('Best rated'),
  priceUp('Cheapest'),
  priceDown('Most expensive');

  const SiteSort(this.label);

  final String label;
}

class SiteQuery extends Equatable {
  const SiteQuery({
    this.text = '',
    this.amenities = const {},
    this.maxCents = topPrice,
    this.type,
    this.sort = SiteSort.rating,
    this.dates,
  });

  static const topPrice = 4000;

  final String text;
  final Set<Amenity> amenities;
  final int maxCents;
  final PlotType? type;
  final SiteSort sort;

  /// Only sites with a free plot for these dates.
  final StayDates? dates;

  int get activeFilters =>
      amenities.length +
      (maxCents < topPrice ? 1 : 0) +
      (type == null ? 0 : 1) +
      (dates == null ? 0 : 1);

  bool _hasPlot(Campsite site, Iterable<Occupancy> occupied) {
    if (type == PlotType.van && !site.amenities.contains(Amenity.power)) {
      return false;
    }
    final stay = dates;
    if (stay == null) return true;
    if (datesProblem(site, stay, stay.start) != null) return false;
    final taken = takenPlots(occupied, site.id, stay);
    return Plot.all.any(
      (p) => !taken.contains(p.number) && (type == null || p.type == type),
    );
  }

  List<Campsite> apply(
    Iterable<Campsite> sites, {
    required Iterable<Occupancy> occupied,
    required double Function(String siteId) rating,
  }) =>
      sites
          .where(
            (s) =>
                s.amenities.containsAll(amenities) &&
                s.priceCents <= maxCents &&
                '${s.name} ${s.region}'.toLowerCase().contains(
                  text.trim().toLowerCase(),
                ) &&
                _hasPlot(s, occupied),
          )
          .toList()
        ..sort(
          (a, b) => switch (sort) {
            SiteSort.rating => rating(b.id).compareTo(rating(a.id)),
            SiteSort.priceUp => a.priceCents.compareTo(b.priceCents),
            SiteSort.priceDown => b.priceCents.compareTo(a.priceCents),
          },
        );

  SiteQuery copyWith({
    String? text,
    Set<Amenity>? amenities,
    int? maxCents,
    PlotType? Function()? type,
    SiteSort? sort,
    StayDates? Function()? dates,
  }) => SiteQuery(
    text: text ?? this.text,
    amenities: amenities ?? this.amenities,
    maxCents: maxCents ?? this.maxCents,
    type: type == null ? this.type : type(),
    sort: sort ?? this.sort,
    dates: dates == null ? this.dates : dates(),
  );

  @override
  List<Object?> get props => [text, amenities, maxCents, type, sort, dates];
}
