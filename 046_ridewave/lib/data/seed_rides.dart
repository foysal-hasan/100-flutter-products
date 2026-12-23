import 'package:ridewave/core/core.dart';

import '../domain/place.dart';
import '../domain/pricing.dart';
import '../domain/ride.dart';
import 'repositories.dart';
import 'seed_directory.dart';

final seedNow = DateTime.now();

/// [days] ago at [hour], or an hour ago when that would be in the future.
DateTime past(int days, int hour, [int minute = 0]) {
  final date = DateTime(
    seedNow.year,
    seedNow.month,
    seedNow.day - days,
    hour,
    minute,
  );
  return date.isBefore(seedNow)
      ? date
      : seedNow.subtract(const Duration(hours: 1));
}

DateTime next(int days, int hour, [int minute = 0]) =>
    DateTime(seedNow.year, seedNow.month, seedNow.day + days, hour, minute);

const homeName = 'Home';

Place spot(String name) => switch (name) {
  homeName => const Place(
    id: 'p1',
    name: homeName,
    address: '27 Linden Avenue',
    x: 0.7,
    y: 0.26,
  ),
  'Office' => const Place(
    id: 'p2',
    name: 'Office',
    address: 'Northgate Tower, Floor 9',
    x: 0.5,
    y: 0.12,
  ),
  _ => landmarkPlaces.firstWhere((p) => p.name == name),
};

int _rideCount = 0;

Json _ride(
  String from,
  String to,
  String driver,
  DateTime at, {
  int rating = 5,
  int tip = 0,
  bool business = false,
  String payment = 'visa',
  List<String> compliments = const [],
  List<String> stops = const [],
  String? promo,
  int discount = 0,
}) {
  final type = RideType.values.byName(
    driverSeed.firstWhere((d) => d['id'] == driver)['type'] as String,
  );
  final points = [spot(from), ...stops.map(spot), spot(to)];
  final km = CityGrid.length(points);
  final quote = Fare.quote(type: type, km: km, at: at, stops: stops.length);
  return rideToJson(
    Ride(
      id: 'r${++_rideCount}',
      pickup: points.first,
      destination: points.last,
      stops: points.sublist(1, points.length - 1),
      type: type,
      driverId: driver,
      km: km,
      minutes: tripMinutes(km, stops: stops.length),
      fare: Fare(
        base: quote.base,
        distance: quote.distance,
        stops: quote.stops,
        demand: quote.demand,
        discount: discount,
      ),
      date: at,
      paymentId: payment,
      business: business,
      rating: rating,
      tip: tip,
      compliments: compliments,
      promoCode: promo,
    ),
  );
}

Json _cancelled(String to, String driver, DateTime at, int fee) => rideToJson(
  Ride(
    id: 'r${++_rideCount}',
    pickup: spot(homeName),
    destination: spot(to),
    type: RideType.wave,
    driverId: driver,
    km: 0,
    minutes: 0,
    fare: Fare(cancellation: fee),
    date: at,
    paymentId: 'visa',
    status: RideStatus.cancelled,
  ),
);

final List<Json> rideSeed = [
  _ride(homeName, 'Office', 'd1', past(0, 8, 12), rating: 0, business: true),
  _ride(
    'Office',
    'Meridian Airport',
    'd8',
    past(1, 14, 5),
    business: true,
    tip: 300,
    compliments: ['Smooth driving', 'Helped with bags'],
  ),
  _ride('Saffron Table', homeName, 'd5', past(2, 21, 40), rating: 0),
  _ride(
    homeName,
    'Pulse Gym',
    'd3',
    past(3, 6, 50),
    rating: 4,
    payment: 'wavecash',
  ),
  _ride(
    homeName,
    'Office',
    'd1',
    past(4, 8, 20),
    business: true,
    compliments: ['Great chat'],
  ),
  _cancelled('Lantern Cinema', 'd4', past(5, 19, 30), 300),
  _ride(
    homeName,
    'Orchard Rise',
    'd6',
    past(6, 11),
    stops: ['Market Hall'],
    tip: 200,
  ),
  _ride(
    'Office',
    'Central Station',
    'd3',
    past(8, 17, 35),
    business: true,
    rating: 4,
  ),
  _ride(
    'Central Station',
    homeName,
    'd5',
    past(9, 20, 10),
    payment: 'wavecash',
  ),
  _ride(
    homeName,
    'Botanic Garden',
    'd2',
    past(11, 10, 30),
    promo: 'WEEKEND20',
    discount: 340,
  ),
  _ride(homeName, 'Office', 'd4', past(12, 8, 5), business: true, rating: 3),
  _ride('Office', 'Saffron Table', 'd1', past(13, 18, 30), tip: 100),
  _ride(homeName, 'City Hospital', 'd2', past(16, 9, 15)),
  _ride(
    homeName,
    'Meridian Airport',
    'd8',
    past(20, 5, 30),
    business: true,
    tip: 500,
    compliments: ['On time'],
  ),
  _ride(
    'Meridian Airport',
    homeName,
    'd9',
    past(23, 22, 10),
    business: true,
    rating: 4,
  ),
  _ride(homeName, 'Pulse Gym', 'd3', past(26, 6, 45), payment: 'wavecash'),
  _ride(homeName, 'Office', 'd1', past(29, 8, 15), business: true),
  _ride('Office', 'Harbour Theatre', 'd6', past(34, 19), tip: 200),
  _ride(homeName, 'Central Station', 'd5', past(41, 7, 30)),
  _ride('Central Station', homeName, 'd1', past(44, 21, 15), rating: 4),
  _ride(homeName, 'Tidewater Mall', 'd4', past(52, 13), rating: 4),
  _cancelled('Office', '', past(58, 8), 0),
  _ride(homeName, 'Orchard Rise', 'd2', past(66, 12), tip: 200),
  _ride(homeName, 'Meridian Airport', 'd9', past(79, 6), business: true),
  _ride('Saffron Table', homeName, 'd1', past(93, 22, 20)),
  _ride(homeName, 'Harbour Theatre', 'd6', past(110, 19, 10)),
  _ride(homeName, 'Botanic Garden', 'd5', past(131, 11)),
  _ride('Office', homeName, 'd1', past(148, 18), business: true),
];
