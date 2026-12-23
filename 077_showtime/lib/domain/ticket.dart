import 'package:showtime/core/core.dart';

/// A paid booking. Copies the screening details so history stays correct when
/// the schedule changes.
class Ticket extends Entity {
  const Ticket({
    required this.id,
    required this.code,
    required this.screeningId,
    required this.movieId,
    required this.cinemaId,
    required this.screen,
    required this.format,
    required this.startsAt,
    required this.minutes,
    required this.seats,
    required this.fares,
    required this.snacks,
    required this.totalCents,
    required this.feeCents,
    required this.pointsEarned,
    required this.pointsSpent,
    required this.cardLabel,
    required this.bookedAt,
    this.cancelledAt,
    this.refundCents = 0,
  });

  @override
  final String id;
  final String code;
  final String screeningId;
  final String movieId;
  final String cinemaId;
  final int screen;
  final String format;
  final DateTime startsAt;
  final int minutes;
  final List<String> seats;

  /// Fare name to number of tickets.
  final Map<String, int> fares;

  /// Snack name to quantity.
  final Map<String, int> snacks;
  final int totalCents;
  final int feeCents;
  final int pointsEarned;
  final int pointsSpent;
  final String cardLabel;
  final DateTime bookedAt;
  final DateTime? cancelledAt;
  final int refundCents;

  static const refundWindow = Duration(hours: 2);

  bool get isCancelled => cancelledAt != null;

  DateTime get endsAt => startsAt.add(Duration(minutes: minutes));

  bool isUpcoming(DateTime now) => !isCancelled && startsAt.isAfter(now);

  bool isPlaying(DateTime now) =>
      !isCancelled && !startsAt.isAfter(now) && endsAt.isAfter(now);

  bool isWatched(DateTime now) => !isCancelled && !endsAt.isAfter(now);

  /// Everything except the booking fee until two hours before the film, then
  /// nothing.
  int refundIfCancelled(DateTime now) =>
      isUpcoming(now) && startsAt.difference(now) >= refundWindow
      ? totalCents - feeCents
      : 0;

  Ticket cancel(DateTime now) => Ticket(
    id: id,
    code: code,
    screeningId: screeningId,
    movieId: movieId,
    cinemaId: cinemaId,
    screen: screen,
    format: format,
    startsAt: startsAt,
    minutes: minutes,
    seats: seats,
    fares: fares,
    snacks: snacks,
    totalCents: totalCents,
    feeCents: feeCents,
    pointsEarned: pointsEarned,
    pointsSpent: pointsSpent,
    cardLabel: cardLabel,
    bookedAt: bookedAt,
    cancelledAt: now,
    refundCents: refundIfCancelled(now),
  );

  @override
  List<Object?> get props => [id, startsAt, seats, totalCents, cancelledAt];
}
