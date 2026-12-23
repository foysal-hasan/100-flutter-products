import 'package:ridewave/core/core.dart';

import '../domain/place.dart';
import '../domain/pricing.dart';
import '../domain/reservation.dart';
import '../domain/ride.dart';

Place _placeFrom(Json json) => Place(
  id: json['id'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
  kind: PlaceKind.values.byName(json['kind'] as String? ?? 'favourite'),
);

Json _placeTo(Place p) => {
  'id': p.id,
  'name': p.name,
  'address': p.address,
  'x': p.x,
  'y': p.y,
  'kind': p.kind.name,
};

DateTime _date(Object? value) => DateTime.parse(value as String);

RestRepository<Place> placeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/places',
  fromJson: _placeFrom,
  toJson: _placeTo,
);

RestRepository<Landmark> landmarkRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/landmarks',
  fromJson: (json) =>
      Landmark(place: _placeFrom(json), category: json['category'] as String),
  toJson: (l) => {..._placeTo(l.place), 'category': l.category},
);

RestRepository<Driver> driverRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/drivers',
  fromJson: (json) => Driver(
    id: json['id'] as String,
    name: json['name'] as String,
    type: RideType.values.byName(json['type'] as String),
    vehicle: json['vehicle'] as String,
    colour: json['colour'] as String,
    plate: json['plate'] as String,
    rating: (json['rating'] as num).toDouble(),
    trips: json['trips'] as int,
    since: json['since'] as int,
    languages: json['languages'] as String,
    about: json['about'] as String,
    favourite: json['favourite'] as bool? ?? false,
    blocked: json['blocked'] as bool? ?? false,
  ),
  toJson: (d) => {
    'id': d.id,
    'name': d.name,
    'type': d.type.name,
    'vehicle': d.vehicle,
    'colour': d.colour,
    'plate': d.plate,
    'rating': d.rating,
    'trips': d.trips,
    'since': d.since,
    'languages': d.languages,
    'about': d.about,
    'favourite': d.favourite,
    'blocked': d.blocked,
  },
);

RestRepository<Ride> rideRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/rides',
  fromJson: (json) {
    final fare = json['fare'] as Json;
    return Ride(
      id: json['id'] as String,
      pickup: _placeFrom(json['pickup'] as Json),
      destination: _placeFrom(json['destination'] as Json),
      stops: [
        for (final s in json['stops'] as List<dynamic>) _placeFrom(s as Json),
      ],
      type: RideType.values.byName(json['type'] as String),
      driverId: json['driverId'] as String,
      km: (json['km'] as num).toDouble(),
      minutes: json['minutes'] as int,
      fare: Fare(
        base: fare['base'] as int,
        distance: fare['distance'] as int,
        stops: fare['stops'] as int,
        demand: fare['demand'] as int,
        discount: fare['discount'] as int,
        cancellation: fare['cancellation'] as int,
      ),
      date: _date(json['date']),
      paymentId: json['paymentId'] as String,
      status: RideStatus.values.byName(json['status'] as String),
      business: json['business'] as bool,
      rating: json['rating'] as int,
      tip: json['tip'] as int,
      compliments: (json['compliments'] as List<dynamic>).cast<String>(),
      promoCode: json['promoCode'] as String?,
    );
  },
  toJson: rideToJson,
);

Json rideToJson(Ride r) => {
  'id': r.id,
  'pickup': _placeTo(r.pickup),
  'destination': _placeTo(r.destination),
  'stops': r.stops.map(_placeTo).toList(),
  'type': r.type.name,
  'driverId': r.driverId,
  'km': r.km,
  'minutes': r.minutes,
  'fare': {
    'base': r.fare.base,
    'distance': r.fare.distance,
    'stops': r.fare.stops,
    'demand': r.fare.demand,
    'discount': r.fare.discount,
    'cancellation': r.fare.cancellation,
  },
  'date': r.date.toIso8601String(),
  'paymentId': r.paymentId,
  'status': r.status.name,
  'business': r.business,
  'rating': r.rating,
  'tip': r.tip,
  'compliments': r.compliments,
  'promoCode': r.promoCode,
};

RestRepository<Reservation> reservationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/reservations',
      fromJson: (json) => Reservation(
        id: json['id'] as String,
        pickup: _placeFrom(json['pickup'] as Json),
        destination: _placeFrom(json['destination'] as Json),
        type: RideType.values.byName(json['type'] as String),
        at: _date(json['at']),
        paymentId: json['paymentId'] as String,
        note: json['note'] as String,
      ),
      toJson: (r) => {
        'id': r.id,
        'pickup': _placeTo(r.pickup),
        'destination': _placeTo(r.destination),
        'type': r.type.name,
        'at': r.at.toIso8601String(),
        'paymentId': r.paymentId,
        'note': r.note,
      },
    );

RestRepository<Promo> promoRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/promos',
  fromJson: (json) => Promo(
    id: json['id'] as String,
    code: json['code'] as String,
    title: json['title'] as String,
    percentOff: json['percentOff'] as int,
    capCents: json['capCents'] as int,
    minFareCents: json['minFareCents'] as int,
    expires: _date(json['expires']),
    usesLeft: json['usesLeft'] as int,
    claimed: json['claimed'] as bool,
  ),
  toJson: (p) => {
    'id': p.id,
    'code': p.code,
    'title': p.title,
    'percentOff': p.percentOff,
    'capCents': p.capCents,
    'minFareCents': p.minFareCents,
    'expires': p.expires.toIso8601String(),
    'usesLeft': p.usesLeft,
    'claimed': p.claimed,
  },
);
