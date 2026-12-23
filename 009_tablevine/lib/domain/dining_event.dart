import 'package:tablevine/core/core.dart' show Entity;

import 'booking.dart';

/// A ticketed evening such as a tasting menu.
class DiningEvent extends Entity {
  const DiningEvent({
    required this.id,
    required this.venueId,
    required this.title,
    required this.summary,
    required this.programme,
    required this.at,
    required this.minutes,
    required this.price,
    required this.capacity,
    required this.sold,
  });

  static const maxTickets = 6;
  static const freeCancelHours = 72;

  @override
  final String id;
  final String venueId;
  final String title;
  final String summary;

  /// Courses or parts of the evening.
  final List<String> programme;
  final DateTime at;
  final int minutes;

  /// Cents per person.
  final int price;
  final int capacity;

  /// Tickets bought by other guests.
  final int sold;

  /// Seats left after the user's own active bookings.
  int seatsLeft(Iterable<Booking> bookings) =>
      (capacity -
              sold -
              bookings
                  .where((b) => b.eventId == id && !b.isCancelled)
                  .fold<int>(0, (sum, b) => sum + b.party))
          .clamp(0, capacity);

  int maxFor(Iterable<Booking> bookings) =>
      seatsLeft(bookings).clamp(0, maxTickets);

  @override
  List<Object?> get props => [
    id,
    venueId,
    title,
    summary,
    programme,
    at,
    minutes,
    price,
    capacity,
    sold,
  ];
}
