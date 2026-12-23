import 'package:skybound/core/core.dart';

import 'booking.dart';
import 'fares.dart';
import 'flight.dart';

enum MilesTier {
  blue('Blue', 0),
  silver('Silver', 20000),
  gold('Gold', 60000);

  const MilesTier(this.label, this.threshold);

  final String label;
  final int threshold;
}

class MilesEntry extends Equatable {
  const MilesEntry({
    required this.title,
    required this.date,
    required this.miles,
    required this.bookingId,
  });

  final String title;
  final DateTime date;

  /// Negative when redeemed.
  final int miles;
  final String bookingId;

  @override
  List<Object?> get props => [title, date, miles, bookingId];
}

/// Loyalty account derived from the bookings of the account holder.
class MilesAccount {
  MilesAccount._(this.entries);

  /// Flown legs earn their distance times the cabin and fare; cancelled
  /// bookings earn nothing and give redeemed miles back.
  factory MilesAccount.of(
    List<Booking> bookings,
    Flight? Function(String id) flightOf,
    DateTime now,
  ) {
    final entries = <MilesEntry>[];
    for (final b in bookings.where((b) => !b.isCancelled)) {
      if (b.milesUsed > 0) {
        entries.add(
          MilesEntry(
            title: 'Used for ${b.id}',
            date: b.bookedAt,
            miles: -b.milesUsed,
            bookingId: b.id,
          ),
        );
      }
      for (final leg in b.legs) {
        final flight = flightOf(leg.flightId);
        if (flight == null || flight.arrivalAt(leg.date).isAfter(now)) continue;
        entries.add(
          MilesEntry(
            title: '${flight.origin.city} to ${flight.destination.city}',
            date: leg.date,
            miles: earned(flight, b.cabin, b.family),
            bookingId: b.id,
          ),
        );
      }
    }
    return MilesAccount._(entries..sort((a, b) => b.date.compareTo(a.date)));
  }

  /// Newest first.
  final List<MilesEntry> entries;

  static int earned(Flight flight, CabinClass cabin, FareFamily family) {
    final cabinRate = switch (cabin) {
      CabinClass.economy => 1.0,
      CabinClass.premium => 1.5,
      CabinClass.business => 2.0,
    };
    final fareRate = family == FareFamily.light ? 0.5 : 1.0;
    final miles = flight.origin.distanceTo(flight.destination) * 0.621;
    return (miles * cabinRate * fareRate / 10).round() * 10;
  }

  int get balance => entries.fold(0, (sum, e) => sum + e.miles);

  /// Lifetime earnings decide the tier; spending never lowers it.
  int get lifetime =>
      entries.where((e) => e.miles > 0).fold(0, (sum, e) => sum + e.miles);

  MilesTier get tier =>
      MilesTier.values.lastWhere((t) => lifetime >= t.threshold);

  MilesTier? get nextTier =>
      MilesTier.values.where((t) => t.threshold > lifetime).firstOrNull;

  double get tierProgress {
    final next = nextTier;
    if (next == null) return 1;
    return (lifetime - tier.threshold) / (next.threshold - tier.threshold);
  }
}
