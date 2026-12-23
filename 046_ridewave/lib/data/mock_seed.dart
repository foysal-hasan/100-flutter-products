import 'package:ridewave/core/core.dart';

import 'seed_directory.dart';
import 'seed_rides.dart';

Json _saved(String id, String name, String address, String at, String kind) {
  final target = spot(at);
  return {
    'id': id,
    'name': name,
    'address': address,
    'x': target.x,
    'y': target.y,
    'kind': kind,
  };
}

Json _spotJson(String name) {
  final p = spot(name);
  return {'id': p.id, 'name': p.name, 'address': p.address, 'x': p.x, 'y': p.y};
}

Json _entry(String id, String title, int cents, DateTime at, [String? ride]) =>
    {
      'id': id,
      'title': title,
      'cents': cents,
      'date': at.toIso8601String(),
      'rideId': ride,
    };

Json _message(String text, DateTime at, {bool rider = true}) => {
  'text': text,
  'at': at.toIso8601String(),
  'fromRider': rider,
};

Json _promo(
  String code,
  String title,
  int percent,
  int cap,
  int minimum,
  int days,
  int uses, {
  bool claimed = true,
}) => {
  'id': 'promo-${code.toLowerCase()}',
  'code': code,
  'title': title,
  'percentOff': percent,
  'capCents': cap,
  'minFareCents': minimum,
  'expires': next(days, 23, 59).toIso8601String(),
  'usesLeft': uses,
  'claimed': claimed,
};

/// WaveCash movement for a seeded ride, matching its receipt.
Json _walletRide(String entryId, String rideId) {
  final json = rideSeed.firstWhere((r) => r['id'] == rideId);
  final fare = json['fare'] as Json;
  final total =
      (fare['base'] as int) +
      (fare['distance'] as int) +
      (fare['demand'] as int) +
      (json['tip'] as int);
  return _entry(
    entryId,
    'Trip to ${(json['destination'] as Json)['name']}',
    -total,
    DateTime.parse(json['date'] as String),
    rideId,
  );
}

final MockSeed mockSeed = {
  'landmarks': landmarkSeed,
  'drivers': driverSeed,
  'places': [
    _saved('p1', homeName, '27 Linden Avenue', homeName, 'home'),
    _saved('p2', 'Office', 'Northgate Tower, Floor 9', 'Office', 'work'),
    _saved('p3', 'Pulse Gym', '5 Riverside Walk', 'Pulse Gym', 'favourite'),
    _saved('p4', 'Mum and Dad', '61 Orchard Rise', 'Orchard Rise', 'favourite'),
    _saved(
      'p5',
      'Saffron Table',
      '88 Market Lane',
      'Saffron Table',
      'favourite',
    ),
  ],
  'rides': rideSeed,
  'reservations': [
    {
      'id': 's1',
      'pickup': _spotJson(homeName),
      'destination': _spotJson('Meridian Airport'),
      'type': 'van',
      'at': next(1, 5, 45).toIso8601String(),
      'paymentId': 'visa',
      'note': 'Two suitcases and a cello case',
    },
    {
      'id': 's2',
      'pickup': _spotJson('Office'),
      'destination': _spotJson('Harbour Theatre'),
      'type': 'comfort',
      'at': next(4, 18, 40).toIso8601String(),
      'paymentId': 'mc',
      'note': '',
    },
    {
      'id': 's3',
      'pickup': _spotJson(homeName),
      'destination': _spotJson('City Hospital'),
      'type': 'wave',
      'at': next(9, 9, 10).toIso8601String(),
      'paymentId': 'visa',
      'note': 'Main entrance please',
    },
  ],
  'promos': [
    _promo('WEEKEND20', '20% off weekend trips', 20, 600, 1000, 4, 2),
    _promo('RAINYDAY', 'Stay dry for less', 15, 400, 800, 19, 1),
    _promo('SPRINGRIDE', 'Seasonal thank-you', 25, 500, 0, -12, 1),
    _promo(
      'AIRPORT10',
      '10% off airport runs',
      10,
      1000,
      2000,
      40,
      3,
      claimed: false,
    ),
    _promo('HELLOWAVE', 'Half-price ride', 50, 800, 500, 25, 1, claimed: false),
  ],
  'payment_methods': [
    {
      'id': 'visa',
      'kind': 'card',
      'brand': 'Visa',
      'last4': '4242',
      'expiryMonth': 8,
      'expiryYear': seedNow.year + 2,
      'isDefault': true,
    },
    {
      'id': 'mc',
      'kind': 'card',
      'brand': 'Mastercard',
      'last4': '7318',
      'expiryMonth': seedNow.month,
      'expiryYear': seedNow.year,
      'isDefault': false,
    },
    {
      'id': 'wavecash',
      'kind': 'wavecash',
      'brand': '',
      'last4': '',
      'expiryMonth': 0,
      'expiryYear': 0,
      'isDefault': false,
    },
    {
      'id': 'cash',
      'kind': 'cash',
      'brand': '',
      'last4': '',
      'expiryMonth': 0,
      'expiryYear': 0,
      'isDefault': false,
    },
  ],
  'wallet_entries': [
    _walletRide('w1', 'r4'),
    _entry('w2', 'Top-up from Visa', 2500, past(7, 12)),
    _walletRide('w3', 'r9'),
    _entry('w4', 'Fare correction', 450, past(14, 10)),
    _walletRide('w5', 'r16'),
    _entry('w6', 'Top-up from Visa', 3000, past(30, 9)),
  ],
  'tickets': [
    {
      'id': 't1',
      'rideId': 'r7',
      'topic': 'lostItem',
      'messages': [
        _message('I left a grey umbrella on the back seat.', past(6, 13)),
        _message(
          'Mei found it and can drop it at our Market Lane office tomorrow after 10:00. Does that work?',
          past(5, 9),
          rider: false,
        ),
      ],
      'resolved': false,
    },
    {
      'id': 't2',
      'rideId': 'r11',
      'topic': 'fare',
      'messages': [
        _message('The driver took a detour around the bridge.', past(12, 9)),
        _message(
          'Thanks for flagging this. We returned \$4.50 to your WaveCash balance.',
          past(12, 15),
          rider: false,
        ),
        _message('Great, thank you.', past(11, 8)),
      ],
      'resolved': true,
    },
  ],
  'contacts': [
    {'id': 'c1', 'name': 'Nadia Rowe', 'phone': '555 0142', 'autoShare': true},
    {
      'id': 'c2',
      'name': 'Marcus Webb',
      'phone': '555 0177',
      'autoShare': false,
    },
  ],
};
