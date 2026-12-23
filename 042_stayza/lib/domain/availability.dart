import 'package:stayza/core/core.dart';

import 'booking.dart';
import 'listing.dart';

/// Furthest day that can be booked, counted from today.
const bookingHorizonDays = 365;

/// Everything that takes nights at [listing]. [ignore] skips one booking, so a
/// stay can move onto its own dates.
List<DateSpan> takenSpans(
  Listing listing,
  List<Booking> bookings, {
  String? ignore,
}) => [
  ...listing.blocked,
  for (final b in bookings)
    if (b.listingId == listing.id && !b.isCancelled && b.id != ignore) b.span,
];

bool isFree(List<DateSpan> taken, DateSpan stay) =>
    taken.every((span) => !span.overlaps(stay));

/// Why [stay] cannot be booked at [listing], or null when it can.
String? stayProblem(
  Listing listing,
  List<DateSpan> taken,
  DateSpan stay, {
  required DateTime now,
}) {
  if (stay.from.isBefore(now.dateOnly)) return 'Check-in is in the past.';
  if (stay.nights < 1) return 'Choose at least one night.';
  if (stay.nights < listing.minNights) {
    return 'The host asks for at least ${listing.minNights} nights.';
  }
  if (!isFree(taken, stay)) return 'Some of these nights are taken.';
  return null;
}

/// Earliest free stay of [nights], starting [lead] days from [now], or null
/// when nothing opens up within the booking horizon.
DateSpan? nextOpening(
  Listing listing,
  List<DateSpan> taken, {
  required DateTime now,
  required int nights,
  int lead = 1,
}) {
  final length = nights < listing.minNights ? listing.minNights : nights;
  for (var day = lead; day < bookingHorizonDays; day++) {
    final stay = DateSpan(
      DateTime(now.year, now.month, now.day + day),
      DateTime(now.year, now.month, now.day + day + length),
    );
    if (isFree(taken, stay)) return stay;
  }
  return null;
}
