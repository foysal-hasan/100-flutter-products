import 'package:campnest/core/core.dart';

import 'site.dart';

/// Nights from [start]; the check-out morning is free for the next guest.
class StayDates extends Equatable {
  StayDates(DateTime start, this.nights) : start = start.dateOnly;

  static const maxNights = 21;

  final DateTime start;
  final int nights;

  DateTime get end => DateTime(start.year, start.month, start.day + nights);

  List<DateTime> get each => [
    for (var i = 0; i < nights; i++)
      DateTime(start.year, start.month, start.day + i),
  ];

  bool overlaps(StayDates other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  @override
  List<Object?> get props => [start, nights];
}

/// A plot reserved by someone else.
class Occupancy extends Entity {
  const Occupancy({
    required this.id,
    required this.siteId,
    required this.plot,
    required this.dates,
  });

  @override
  final String id;
  final String siteId;
  final int plot;
  final StayDates dates;

  @override
  List<Object?> get props => [id, siteId, plot, dates];
}

enum Extra {
  firewood('Firewood bundle', 'Seasoned birch, waiting at your plot', 800),
  breakfast('Farm breakfast', 'Bread, eggs and coffee each morning', 900),
  canoe('Canoe for a day', 'Two paddles and life vests', 2800),
  lateCheckout('Late check-out', 'Stay until 15:00', 1200);

  const Extra(this.label, this.about, this.cents);

  final String label;
  final String about;
  final int cents;

  /// Breakfast is priced per guest and night, the rest once.
  int costFor(int guests, int nights) =>
      this == breakfast ? cents * guests * nights : cents;
}

/// Everything the guest chose. Prices are derived from it.
class StayDraft extends Equatable {
  const StayDraft({
    required this.dates,
    this.guests = 2,
    this.pets = 0,
    this.plot,
    this.extras = const {},
  });

  final StayDates dates;
  final int guests;
  final int pets;
  final Plot? plot;
  final Set<Extra> extras;

  StayDraft copyWith({
    StayDates? dates,
    int? guests,
    int? pets,
    Plot? Function()? plot,
    Set<Extra>? extras,
  }) => StayDraft(
    dates: dates ?? this.dates,
    guests: guests ?? this.guests,
    pets: pets ?? this.pets,
    plot: plot == null ? this.plot : plot(),
    extras: extras ?? this.extras,
  );

  @override
  List<Object?> get props => [dates, guests, pets, plot, extras];
}

/// Price of one night before extras, in cents. Fridays and Saturdays cost 20%
/// more, July and August 15% more, waterfront plots 25% more.
int nightRate(Campsite site, Plot plot, DateTime night) {
  final weekend =
      night.weekday == DateTime.friday || night.weekday == DateTime.saturday;
  final peak = night.month == DateTime.july || night.month == DateTime.august;
  return (site.priceCents *
          plot.type.factor *
          (plot.isWaterfront ? 1.25 : 1) *
          (weekend ? 1.2 : 1) *
          (peak ? 1.15 : 1))
      .round();
}

/// Itemised price in cents.
class StayQuote extends Equatable {
  const StayQuote({
    required this.nights,
    required this.guests,
    required this.pets,
    required this.extras,
    required this.discount,
  });

  factory StayQuote.of(Campsite site, StayDraft draft) {
    final plot = draft.plot ?? const Plot(5);
    final nights = draft.dates.each.fold(
      0,
      (sum, night) => sum + nightRate(site, plot, night),
    );
    return StayQuote(
      nights: nights,
      guests: (draft.guests - 2).clamp(0, 99) * guestCents * draft.dates.nights,
      pets: draft.pets * petCents,
      extras: draft.extras.fold(
        0,
        (sum, e) => sum + e.costFor(draft.guests, draft.dates.nights),
      ),
      discount: draft.dates.nights >= 7 ? (nights * 0.1).round() : 0,
    );
  }

  /// Per night for each guest above two.
  static const guestCents = 400;

  /// Per stay.
  static const petCents = 500;

  final int nights;
  final int guests;
  final int pets;
  final int extras;

  /// Ten percent off the nights for a week or longer.
  final int discount;

  int get total => nights + guests + pets + extras - discount;

  @override
  List<Object?> get props => [nights, guests, pets, extras, discount];
}

Set<int> takenPlots(
  Iterable<Occupancy> occupied,
  String siteId,
  StayDates dates,
) => {
  for (final o in occupied)
    if (o.siteId == siteId && o.dates.overlaps(dates)) o.plot,
};

/// Explains why the dates cannot be booked, or returns null.
String? datesProblem(Campsite site, StayDates dates, DateTime now) {
  if (dates.start.isBefore(now.dateOnly)) return 'Choose a future date';
  if (dates.nights < 1) return 'Choose a check-out date';
  if (dates.nights > StayDates.maxNights) {
    return 'Stays are limited to ${StayDates.maxNights} nights';
  }
  if (!dates.each.every(site.isOpen)) {
    return 'Open ${monthName(site.openMonth)} to '
        '${monthName(site.closeMonth)} only';
  }
  if (dates.nights < site.minNights) {
    return 'Minimum stay is ${site.minNights} nights';
  }
  return null;
}

/// Explains why the party does not fit, or returns null.
String? partyProblem(Campsite site, StayDraft draft) {
  final plot = draft.plot;
  if (draft.pets > 0 && !site.amenities.contains(Amenity.pets)) {
    return 'Pets are not allowed here';
  }
  if (plot != null && draft.guests > plot.type.maxGuests) {
    return '${plot.type.label}s take up to ${plot.type.maxGuests} guests';
  }
  if (plot?.type == PlotType.van && !site.amenities.contains(Amenity.power)) {
    return 'No campervan hook-ups at this site';
  }
  return null;
}

String monthName(int month) => Fmt.pattern('MMMM', DateTime(2026, month));

String cents(int value) => value % 100 == 0
    ? Fmt.money(value / 100, decimals: 0)
    : Fmt.money(value / 100);
