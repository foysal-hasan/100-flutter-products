import 'package:parkspot/core/core.dart';

import 'lot.dart';
import 'vehicle.dart';

enum BookingStatus { confirmed, used, cancelled }

/// A bay reserved ahead of time and paid up front.
class Booking extends Entity {
  const Booking({
    required this.id,
    required this.lotId,
    required this.lotName,
    required this.bay,
    required this.plate,
    required this.start,
    required this.end,
    required this.paidCents,
    this.status = BookingStatus.confirmed,
    this.refundedCents = 0,
  });

  /// Drivers may arrive this early without paying more.
  static const earlyArrival = Duration(minutes: 15);

  @override
  final String id;
  final String lotId;
  final String lotName;
  final int bay;
  final String plate;
  final DateTime start;
  final DateTime end;
  final int paidCents;
  final BookingStatus status;
  final int refundedCents;

  Duration get duration => end.difference(start);

  bool isUpcomingAt(DateTime now) =>
      status == BookingStatus.confirmed && end.isAfter(now);

  bool isMissedAt(DateTime now) =>
      status == BookingStatus.confirmed && !end.isAfter(now);

  bool canCheckInAt(DateTime now) =>
      isUpcomingAt(now) && !now.isBefore(start.subtract(earlyArrival));

  Booking close(BookingStatus status, {int refundedCents = 0}) => Booking(
    id: id,
    lotId: lotId,
    lotName: lotName,
    bay: bay,
    plate: plate,
    start: start,
    end: end,
    paidCents: paidCents,
    status: status,
    refundedCents: refundedCents,
  );

  bool overlaps(DateTime from, DateTime to) =>
      start.isBefore(to) && end.isAfter(from);

  @override
  List<Object?> get props => [
    id,
    lotId,
    lotName,
    bay,
    plate,
    start,
    end,
    paidCents,
    status,
    refundedCents,
  ];
}

/// Why this booking cannot be made, or null when it can.
String? bookingError({
  required ParkingLot lot,
  required Vehicle vehicle,
  required int bay,
  required DateTime start,
  required DateTime end,
  required DateTime now,
  required Iterable<Booking> bookings,
}) {
  if (start.isBefore(now)) return 'Choose a start time in the future.';
  final length = end.difference(start);
  if (length < const Duration(minutes: 30)) {
    return 'Bookings are at least 30 minutes.';
  }
  if (length > const Duration(days: 7)) {
    return 'Bookings are at most 7 days.';
  }
  if (!lot.isOpenAt(start)) return '${lot.name} is closed when you arrive.';
  if (!lot.isOpenAt(end)) return '${lot.name} is closed when you leave.';
  if (lot.occupied.contains(bay)) {
    return 'Bay ${ParkingLot.bayLabel(bay)} is taken.';
  }
  final restriction = lot.bayRestriction(bay, vehicle);
  if (restriction != null) return restriction;
  for (final other in bookings) {
    if (!other.isUpcomingAt(now) || !other.overlaps(start, end)) continue;
    if (other.plate == vehicle.plate) {
      return '${vehicle.name} is already booked at ${other.lotName} then.';
    }
    if (other.lotId == lot.id && other.bay == bay) {
      return 'You already hold bay ${ParkingLot.bayLabel(bay)} then.';
    }
  }
  return null;
}
