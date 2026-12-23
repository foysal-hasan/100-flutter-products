import 'package:skybound/core/core.dart';

import 'booking.dart';
import 'fares.dart';
import 'flight.dart';
import 'seats.dart';

/// What the traveller searched for.
class TripQuery extends Equatable {
  const TripQuery({
    required this.from,
    required this.to,
    required this.depart,
    this.back,
    this.adults = 1,
    this.children = 0,
    this.infants = 0,
    this.cabin = CabinClass.economy,
  });

  final String from;
  final String to;
  final DateTime depart;

  /// Return date; null for one way.
  final DateTime? back;
  final int adults;
  final int children;
  final int infants;
  final CabinClass cabin;

  int get travellers => adults + children + infants;
  bool get isRoundTrip => back != null;

  List<PassengerType> get types => [
    for (var i = 0; i < adults; i++) PassengerType.adult,
    for (var i = 0; i < children; i++) PassengerType.child,
    for (var i = 0; i < infants; i++) PassengerType.infant,
  ];

  /// Why this cannot be searched, or null.
  String? get problem {
    if (from == to) return 'Choose two different cities.';
    if (back != null && back!.isBefore(depart)) {
      return 'The return is before the departure.';
    }
    if (infants > adults) return 'Each infant needs an adult lap.';
    if (travellers > 9) return 'Book up to nine people at once.';
    return null;
  }

  TripQuery copyWith({
    String? from,
    String? to,
    DateTime? depart,
    int? adults,
    int? children,
    int? infants,
    CabinClass? cabin,
  }) {
    final next = depart ?? this.depart;
    return TripQuery(
      from: from ?? this.from,
      to: to ?? this.to,
      depart: next,
      // Moving departure past the return keeps the trip valid.
      back: back != null && back!.isBefore(next) ? next : back,
      adults: adults ?? this.adults,
      children: children ?? this.children,
      infants: infants ?? this.infants,
      cabin: cabin ?? this.cabin,
    );
  }

  TripQuery returning(DateTime? date) => TripQuery(
    from: from,
    to: to,
    depart: depart,
    back: date,
    adults: adults,
    children: children,
    infants: infants,
    cabin: cabin,
  );

  @override
  List<Object?> get props => [
    from, to, depart, back, adults, children, infants, cabin, //
  ];
}

/// A booking in progress.
class TripDraft extends Equatable {
  const TripDraft({
    required this.query,
    this.outbound,
    this.inbound,
    this.family = FareFamily.standard,
    this.passengers = const [],
    this.seats = const [[], []],
    this.bags = 0,
    this.hasPriority = false,
    this.miles = 0,
  });

  final TripQuery query;
  final Flight? outbound;
  final Flight? inbound;
  final FareFamily family;
  final List<Passenger> passengers;

  /// Seats per leg, in the order of the seated passengers.
  final List<List<String>> seats;
  final int bags;
  final bool hasPriority;

  /// Miles redeemed.
  final int miles;

  static const priorityPrice = 15;

  /// Extra checked bag, per leg.
  static const bagPrice = 40;

  List<(Flight, DateTime)> get flights => [
    if (outbound != null) (outbound!, query.depart),
    if (inbound != null && query.back != null) (inbound!, query.back!),
  ];

  int faresIn(DateTime today) => [
    for (final (flight, date) in flights)
      for (final type in query.types)
        (fareOn(
                  flight,
                  date,
                  today: today,
                  cabin: query.cabin,
                  family: family,
                ) *
                type.share)
            .round(),
  ].fold(0, (sum, fare) => sum + fare);

  int get seatCost => seats
      .expand((leg) => leg)
      .fold(0, (sum, s) => sum + SeatMap.surcharge(s, family: family));
  int get bagCost => bags * bagPrice * flights.length;
  int get priorityCost =>
      hasPriority ? priorityPrice * query.travellers * flights.length : 0;

  int subtotal(DateTime today) =>
      faresIn(today) + seatCost + bagCost + priorityCost;

  /// Miles pay for at most half of the trip.
  int maxMiles(DateTime today, int balance) {
    final limit = subtotal(today) ~/ 2 * Booking.milesPerDollar;
    final usable = balance < limit ? balance : limit;
    return usable ~/ Booking.milesPerDollar * Booking.milesPerDollar;
  }

  int total(DateTime today) =>
      subtotal(today) - miles ~/ Booking.milesPerDollar;

  TripDraft copyWith({
    Flight? outbound,
    Flight? inbound,
    FareFamily? family,
    List<Passenger>? passengers,
    List<List<String>>? seats,
    int? bags,
    bool? hasPriority,
    int? miles,
  }) => TripDraft(
    query: query,
    outbound: outbound ?? this.outbound,
    inbound: inbound ?? this.inbound,
    family: family ?? this.family,
    passengers: passengers ?? this.passengers,
    seats: seats ?? this.seats,
    bags: bags ?? this.bags,
    hasPriority: hasPriority ?? this.hasPriority,
    miles: miles ?? this.miles,
  );

  @override
  List<Object?> get props => [
    query, outbound, inbound, family, passengers, seats, bags, //
    hasPriority, miles,
  ];
}
