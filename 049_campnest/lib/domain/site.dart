import 'package:campnest/core/core.dart';

enum Amenity {
  water('Drinking water', Icons.water_drop_outlined),
  showers('Showers', Icons.shower_outlined),
  power('Power', Icons.bolt_rounded),
  firePit('Fire pits', Icons.local_fire_department_outlined),
  pets('Pets allowed', Icons.pets_rounded),
  wifi('Wi-Fi', Icons.wifi_rounded),
  shop('Shop', Icons.storefront_outlined),
  playground('Playground', Icons.toys_outlined);

  const Amenity(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// How a stay can be cancelled. [fullDays] is the notice for a full refund.
enum CancellationPolicy {
  flexible('Flexible', 1),
  moderate('Moderate', 7),
  strict('Strict', 14);

  const CancellationPolicy(this.label, this.fullDays);

  final String label;
  final int fullDays;

  /// Share returned when cancelling [days] full days before check-in.
  double refundShare(int days) => days >= fullDays
      ? 1
      : days >= 1 && this != strict
      ? 0.5
      : 0;

  String get summary => switch (this) {
    flexible => 'Full refund until the day before arrival.',
    moderate =>
      'Full refund up to 7 days before, then half until the day '
          'before.',
    strict => 'Full refund up to 14 days before, nothing after that.',
  };
}

enum PlotType {
  tent('Tent pitch', Icons.holiday_village_rounded, 6, 1),
  van('Campervan pitch', Icons.airport_shuttle_rounded, 4, 1.3),
  cabin('Cabin', Icons.cabin_rounded, 5, 2.6);

  const PlotType(this.label, this.icon, this.maxGuests, this.factor);

  final String label;
  final IconData icon;
  final int maxGuests;

  /// Multiplies the site's base price.
  final double factor;
}

/// A numbered spot on the site plan. Every site shares one layout.
class Plot extends Equatable {
  const Plot(this.number) : assert(number >= 1 && number <= count);

  static const count = 16;
  static final all = [for (var n = 1; n <= count; n++) Plot(n)];

  final int number;

  bool get isWaterfront => number <= 4;

  PlotType get type => number <= 8
      ? PlotType.tent
      : number <= 12
      ? PlotType.van
      : PlotType.cabin;

  @override
  List<Object?> get props => [number];
}

class Campsite extends Entity {
  const Campsite({
    required this.id,
    required this.name,
    required this.region,
    required this.about,
    required this.priceCents,
    required this.amenities,
    required this.host,
    required this.policy,
    required this.x,
    required this.y,
    this.openMonth = 1,
    this.closeMonth = 12,
    this.minNights = 1,
    this.houseRules = const [],
    this.nearby = const [],
  });

  @override
  final String id;
  final String name;
  final String region;
  final String about;

  /// Weeknight price of a tent pitch.
  final int priceCents;
  final Set<Amenity> amenities;
  final String host;
  final CancellationPolicy policy;

  /// Position on the regional map, 0 to 1.
  final double x;
  final double y;

  /// First and last open month, both included.
  final int openMonth;
  final int closeMonth;
  final int minNights;
  final List<String> houseRules;
  final List<String> nearby;

  bool get isAllYear => openMonth == 1 && closeMonth == 12;

  bool isOpen(DateTime night) =>
      night.month >= openMonth && night.month <= closeMonth;

  /// The earliest open night on or after [from].
  DateTime nextOpen(DateTime from) {
    final day = from.dateOnly;
    if (isOpen(day)) return day;
    return DateTime(day.month < openMonth ? day.year : day.year + 1, openMonth);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    region,
    about,
    priceCents,
    amenities,
    host,
    policy,
    x,
    y,
    openMonth,
    closeMonth,
    minNights,
    houseRules,
    nearby,
  ];
}

class SavedSite extends Entity {
  const SavedSite({required this.id});

  /// Same as the campsite id.
  @override
  final String id;

  @override
  List<Object?> get props => [id];
}

class SiteReview extends Entity {
  const SiteReview({
    required this.id,
    required this.siteId,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
    this.bookingId = '',
  });

  @override
  final String id;
  final String siteId;
  final String author;
  final int stars;
  final String text;
  final DateTime date;

  /// Set on the user's own reviews.
  final String bookingId;

  @override
  List<Object?> get props => [id, siteId, author, stars, text, date, bookingId];
}

double averageStars(Iterable<SiteReview> reviews) => reviews.isEmpty
    ? 0
    : reviews.fold<int>(0, (s, r) => s + r.stars) / reviews.length;
