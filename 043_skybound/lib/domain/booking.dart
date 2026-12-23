import 'package:skybound/core/core.dart';

import 'fares.dart';
import 'flight.dart';

class Passenger extends Equatable {
  const Passenger({
    required this.travellerId,
    required this.name,
    required this.type,
  });

  final String travellerId;
  final String name;
  final PassengerType type;

  /// Infants travel on a lap.
  bool get needsSeat => type != PassengerType.infant;

  @override
  List<Object?> get props => [travellerId, name, type];
}

/// One flight of a booking. [seats] follows the seated passengers in order.
class Leg extends Equatable {
  const Leg({
    required this.flightId,
    required this.date,
    this.seats = const [],
    this.isCheckedIn = false,
  });

  final String flightId;
  final DateTime date;
  final List<String> seats;
  final bool isCheckedIn;

  Leg copyWith({List<String>? seats, bool? isCheckedIn}) => Leg(
    flightId: flightId,
    date: date,
    seats: seats ?? this.seats,
    isCheckedIn: isCheckedIn ?? this.isCheckedIn,
  );

  @override
  List<Object?> get props => [flightId, date, seats, isCheckedIn];
}

enum CheckInState { early, open, done, closed }

class Booking extends Entity {
  const Booking({
    required this.id,
    required this.legs,
    required this.passengers,
    required this.cabin,
    required this.family,
    required this.total,
    required this.bookedAt,
    this.bags = 0,
    this.hasPriority = false,
    this.milesUsed = 0,
    this.refund,
  });

  static const checkInOpens = Duration(hours: 36);
  static const checkInCloses = Duration(hours: 1);
  static const milesPerDollar = 100;

  /// Six-character reference.
  @override
  final String id;
  final List<Leg> legs;
  final List<Passenger> passengers;
  final CabinClass cabin;
  final FareFamily family;

  /// Dollars paid by card.
  final int total;
  final DateTime bookedAt;

  /// Checked bags bought on top of the fare.
  final int bags;
  final bool hasPriority;
  final int milesUsed;

  /// Dollars returned; set when the booking was cancelled.
  final int? refund;

  bool get isCancelled => refund != null;
  List<Passenger> get seated => passengers.where((p) => p.needsSeat).toList();

  bool isPast(Flight Function(String id) flightOf, DateTime now) =>
      flightOf(legs.last.flightId).arrivalAt(legs.last.date).isBefore(now);

  CheckInState checkIn(int leg, Flight flight, DateTime now) {
    if (legs[leg].isCheckedIn) return CheckInState.done;
    final departure = flight.departureAt(legs[leg].date);
    if (now.isBefore(departure.subtract(checkInOpens))) {
      return CheckInState.early;
    }
    return now.isAfter(departure.subtract(checkInCloses))
        ? CheckInState.closed
        : CheckInState.open;
  }

  /// Dollars returned when cancelled at [now], before [firstDeparture]. Every
  /// fare is fully refundable within 24 hours of booking when departure is at
  /// least 7 days away.
  int refundAt(DateTime now, DateTime firstDeparture) {
    if (isCancelled || !now.isBefore(firstDeparture)) return 0;
    final isCoolingOff =
        now.difference(bookedAt) <= const Duration(hours: 24) &&
        firstDeparture.difference(now) >= const Duration(days: 7);
    return isCoolingOff ? total : (total * family.refund).round();
  }

  Booking copyWith({List<Leg>? legs, int? total, int? bags, int? refund}) =>
      Booking(
        id: id,
        legs: legs ?? this.legs,
        passengers: passengers,
        cabin: cabin,
        family: family,
        total: total ?? this.total,
        bookedAt: bookedAt,
        bags: bags ?? this.bags,
        hasPriority: hasPriority,
        milesUsed: milesUsed,
        refund: refund ?? this.refund,
      );

  Booking withLeg(int index, Leg leg) =>
      copyWith(legs: [for (final (i, l) in legs.indexed) i == index ? leg : l]);

  @override
  List<Object?> get props => [
    id, legs, passengers, cabin, family, total, bookedAt, bags, //
    hasPriority, milesUsed, refund,
  ];
}

/// Cost of moving one leg: the fee per passenger plus any fare increase. Lower
/// fares are not paid back. Null when the fare does not allow changes.
int? changeCost({
  required FareFamily family,
  required List<Passenger> passengers,
  required int oldFare,
  required int newFare,
}) {
  final fee = family.changeFee;
  if (fee == null) return null;
  return passengers.fold<int>(0, (sum, p) {
    final difference = ((newFare - oldFare) * p.type.share).round();
    return sum + fee + (difference > 0 ? difference : 0);
  });
}
