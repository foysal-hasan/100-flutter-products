import 'package:skybound/core/core.dart';

import '../domain/booking.dart';
import '../domain/fares.dart';
import '../domain/flight.dart';
import '../domain/traveller.dart';

RestRepository<Flight> flightRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/flights',
  fromJson: (j) => Flight(
    id: j['id'] as String,
    airline: j['airline'] as String,
    number: j['number'] as String,
    from: j['from'] as String,
    to: j['to'] as String,
    departs: j['departs'] as int,
    duration: j['duration'] as int,
    stops: j['stops'] as int,
    price: (j['price'] as num).toDouble(),
    via: j['via'] as String? ?? '',
    aircraft: j['aircraft'] as String? ?? '',
  ),
  toJson: (f) => {
    'id': f.id,
    'airline': f.airline,
    'number': f.number,
    'from': f.from,
    'to': f.to,
    'departs': f.departs,
    'duration': f.duration,
    'stops': f.stops,
    'price': f.price,
    'via': f.via,
    'aircraft': f.aircraft,
  },
);

RestRepository<Booking> bookingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/bookings',
  fromJson: (j) => Booking(
    id: j['id'] as String,
    legs: [
      for (final l in (j['legs'] as List<dynamic>).cast<Json>())
        Leg(
          flightId: l['flightId'] as String,
          date: DateTime.parse(l['date'] as String),
          seats: (l['seats'] as List<dynamic>).cast<String>(),
          isCheckedIn: l['isCheckedIn'] as bool,
        ),
    ],
    passengers: [
      for (final p in (j['passengers'] as List<dynamic>).cast<Json>())
        Passenger(
          travellerId: p['travellerId'] as String,
          name: p['name'] as String,
          type: PassengerType.values.byName(p['type'] as String),
        ),
    ],
    cabin: CabinClass.values.byName(j['cabin'] as String),
    family: FareFamily.values.byName(j['family'] as String),
    total: j['total'] as int,
    bookedAt: DateTime.parse(j['bookedAt'] as String),
    bags: j['bags'] as int,
    hasPriority: j['hasPriority'] as bool,
    milesUsed: j['milesUsed'] as int,
    refund: j['refund'] as int?,
  ),
  toJson: (b) => {
    'id': b.id,
    'legs': [
      for (final l in b.legs)
        {
          'flightId': l.flightId,
          'date': l.date.toIso8601String(),
          'seats': l.seats,
          'isCheckedIn': l.isCheckedIn,
        },
    ],
    'passengers': [
      for (final p in b.passengers)
        {'travellerId': p.travellerId, 'name': p.name, 'type': p.type.name},
    ],
    'cabin': b.cabin.name,
    'family': b.family.name,
    'total': b.total,
    'bookedAt': b.bookedAt.toIso8601String(),
    'bags': b.bags,
    'hasPriority': b.hasPriority,
    'milesUsed': b.milesUsed,
    'refund': b.refund,
  },
);

RestRepository<Traveller> travellerRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/travellers',
  fromJson: (j) => Traveller(
    id: j['id'] as String,
    name: j['name'] as String,
    birthDate: DateTime.parse(j['birthDate'] as String),
    passport: j['passport'] as String,
    passportExpiry: DateTime.tryParse(j['passportExpiry'] as String? ?? ''),
    isMe: j['isMe'] as bool,
  ),
  toJson: (t) => {
    'id': t.id,
    'name': t.name,
    'birthDate': t.birthDate.toIso8601String(),
    'passport': t.passport,
    'passportExpiry': t.passportExpiry?.toIso8601String(),
    'isMe': t.isMe,
  },
);

RestRepository<FareWatch> watchRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/watches',
  fromJson: (j) => FareWatch(
    id: j['id'] as String,
    from: j['from'] as String,
    to: j['to'] as String,
    date: DateTime.parse(j['date'] as String),
    target: j['target'] as int,
    startPrice: j['startPrice'] as int,
  ),
  toJson: (w) => {
    'id': w.id,
    'from': w.from,
    'to': w.to,
    'date': w.date.toIso8601String(),
    'target': w.target,
    'startPrice': w.startPrice,
  },
);
