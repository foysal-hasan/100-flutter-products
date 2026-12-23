import 'package:tablevine/core/core.dart' show Entity;

import 'availability.dart';
import 'booking.dart';
import 'venue.dart';

/// Watches a fully booked evening for a table that opens up.
class TableAlert extends Entity {
  const TableAlert({
    required this.id,
    required this.venueId,
    required this.day,
    required this.party,
    required this.fromHour,
    required this.toHour,
    required this.createdAt,
  });

  @override
  final String id;
  final String venueId;

  /// Midnight of the wanted day.
  final DateTime day;
  final int party;

  /// Arrival window; [toHour] is included.
  final int fromHour;
  final int toHour;
  final DateTime createdAt;

  bool isExpiredAt(DateTime now) =>
      !now.isBefore(DateTime(day.year, day.month, day.day, toHour, 30));

  /// Tables inside the window that can be booked right now.
  List<TableSlot> matches(
    Venue venue,
    Iterable<Booking> bookings,
    DateTime now,
  ) =>
      availableSlots(
            venue: venue,
            day: day,
            party: party,
            now: now,
            bookings: bookings,
          )
          .where(
            (s) =>
                s.time.hour >= fromHour &&
                !s.time.isAfter(DateTime(day.year, day.month, day.day, toHour)),
          )
          .toList();

  @override
  List<Object?> get props => [
    id,
    venueId,
    day,
    party,
    fromHour,
    toHour,
    createdAt,
  ];
}
