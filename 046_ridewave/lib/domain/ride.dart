import 'package:ridewave/core/core.dart';

import 'place.dart';
import 'pricing.dart';

enum RideStatus { completed, cancelled }

class Driver extends Entity {
  const Driver({
    required this.id,
    required this.name,
    required this.type,
    required this.vehicle,
    required this.colour,
    required this.plate,
    required this.rating,
    required this.trips,
    required this.since,
    required this.languages,
    required this.about,
    this.favourite = false,
    this.blocked = false,
  });

  @override
  final String id;
  final String name;
  final RideType type;
  final String vehicle;
  final String colour;
  final String plate;
  final double rating;
  final int trips;
  final int since;
  final String languages;
  final String about;
  final bool favourite;
  final bool blocked;

  String get firstName => name.split(' ').first;

  /// Favourite and blocked are mutually exclusive.
  Driver mark({bool favourite = false, bool blocked = false}) => Driver(
    id: id,
    name: name,
    type: type,
    vehicle: vehicle,
    colour: colour,
    plate: plate,
    rating: rating,
    trips: trips,
    since: since,
    languages: languages,
    about: about,
    favourite: favourite && !blocked,
    blocked: blocked,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    vehicle,
    colour,
    plate,
    rating,
    trips,
    since,
    languages,
    about,
    favourite,
    blocked,
  ];
}

/// Picks a driver for [type]: never a blocked one, favourites first, then the
/// highest rating. Null when nobody is available.
Driver? matchDriver(Iterable<Driver> drivers, RideType type) {
  final free = drivers.where((d) => d.type == type && !d.blocked).toList()
    ..sort((a, b) {
      if (a.favourite != b.favourite) return a.favourite ? -1 : 1;
      return b.rating.compareTo(a.rating);
    });
  return free.firstOrNull;
}

class Ride extends Entity {
  const Ride({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.type,
    required this.driverId,
    required this.km,
    required this.minutes,
    required this.fare,
    required this.date,
    required this.paymentId,
    this.stops = const [],
    this.status = RideStatus.completed,
    this.business = false,
    this.rating = 0,
    this.tip = 0,
    this.compliments = const [],
    this.promoCode,
  });

  @override
  final String id;
  final Place pickup;
  final Place destination;
  final List<Place> stops;
  final RideType type;

  /// Empty when the trip was cancelled before a match.
  final String driverId;
  final double km;
  final int minutes;
  final Fare fare;
  final DateTime date;
  final String paymentId;
  final RideStatus status;
  final bool business;

  /// Zero until the rider rates the trip.
  final int rating;

  /// Cents.
  final int tip;
  final List<String> compliments;
  final String? promoCode;

  int get total => fare.total + tip;
  bool get isCompleted => status == RideStatus.completed;
  bool get needsRating => isCompleted && rating == 0;

  /// Trips can be rated for a week and tips changed for the same time.
  bool canRate(DateTime now) =>
      isCompleted && now.difference(date) < const Duration(days: 7);

  /// Support accepts reports for 30 days.
  bool canReport(DateTime now) =>
      now.difference(date) < const Duration(days: 30);

  Ride copyWith({
    int? rating,
    int? tip,
    List<String>? compliments,
    bool? business,
  }) => Ride(
    id: id,
    pickup: pickup,
    destination: destination,
    stops: stops,
    type: type,
    driverId: driverId,
    km: km,
    minutes: minutes,
    fare: fare,
    date: date,
    paymentId: paymentId,
    status: status,
    business: business ?? this.business,
    rating: rating ?? this.rating,
    tip: tip ?? this.tip,
    compliments: compliments ?? this.compliments,
    promoCode: promoCode,
  );

  @override
  List<Object?> get props => [
    id,
    pickup,
    destination,
    stops,
    type,
    driverId,
    km,
    minutes,
    fare,
    date,
    paymentId,
    status,
    business,
    rating,
    tip,
    compliments,
    promoCode,
  ];
}

/// Total cents spent on rides taken in the same month as [month].
int monthlySpend(Iterable<Ride> rides, DateTime month) => rides
    .where((r) => r.date.year == month.year && r.date.month == month.month)
    .fold(0, (sum, r) => sum + r.total);
