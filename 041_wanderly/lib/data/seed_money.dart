import 'package:wanderly/core/core.dart';

import 'seed_trips.dart';

/// (id, trip, kind, title, provider, code, start day, start minute, length in
/// minutes, cost, refundable until day or null, paid, cancelled, address)
typedef _B = (
  String,
  String,
  String,
  String,
  String,
  String,
  int,
  int,
  int,
  int,
  int?,
  bool,
  bool,
  String,
);

// Tabular seed data reads better one record per line.
// dart format off
final List<Json> seedBookings = [
  for (final (
        id,
        trip,
        kind,
        title,
        provider,
        code,
        day,
        minute,
        length,
        cost,
        cancelDay,
        paid,
        cancelled,
        address,
      )
      in const <_B>[
        ('b1', 't1', 'flight', 'Outbound to Osaka', 'Northwind Air', 'NW7K2Q', 12, 545, 330, 412, null, true, false, 'Terminal 2, gate B14'),
        ('b2', 't1', 'stay', 'Willow House', 'Hearth Stays', 'HS-48213', 12, 960, 5400, 520, 4, false, false, '14 Willow Lane, Higashiyama'),
        ('b3', 't1', 'table', 'Lantern Lane Kitchen', 'Direct', 'ALEX-3', 14, 1140, 90, 102, 13, false, false, 'Lantern Lane 6, canal side'),
        ('b4', 't1', 'train', 'Day trip to Nara', 'Kansai Lines', 'KL90331', 15, 575, 45, 18, null, true, false, 'Platform 3'),
        ('b5', 't1', 'flight', 'Home from Osaka', 'Northwind Air', 'NW7K2R', 16, 1080, 330, 398, null, true, false, 'Terminal 1'),
        ('b6', 't2', 'flight', 'Outbound to Lisbon', 'Aria Jet', 'AJ55TX', 40, 420, 165, 138, null, true, false, 'Terminal 1, gate A3'),
        ('b7', 't2', 'stay', 'Casa Azulejo', 'Hearth Stays', 'HS-51077', 40, 900, 4080, 310, 33, false, false, 'Rua das Flores 22'),
        ('b8', 't2', 'tour', 'Tile Workshop', 'Studio Barro', 'SB-219', 42, 660, 90, 76, 41, false, false, 'Beco do Forno 9'),
        ('b9', 't3', 'tour', 'Guided trek, 4 people', 'Atlas Trails', 'AT-0098', 76, 420, 5760, 640, 60, false, false, 'Village square, Imlil'),
        ('b10', 't3', 'stay', 'Refuge of the Pass', 'Atlas Trails', 'AT-0099', 77, 1020, 900, 96, 60, false, false, 'High refuge, 3,200 m'),
        ('b11', 't5', 'flight', 'Outbound to Tromso', 'Fjordline', 'FJ81MM', 110, 640, 215, 264, null, true, false, 'Terminal 3'),
        ('b12', 't2', 'table', 'Harbour Grill', 'Direct', 'MORGAN', 41, 780, 90, 54, 40, false, true, 'Doca 4'),
        ('b13', 't4', 'flight', 'Outbound to Keflavik', 'Fjordline', 'FJ20AB', -60, 500, 200, 246, null, true, false, 'Terminal 3'),
        ('b14', 't4', 'stay', 'Lava Loft', 'Hearth Stays', 'HS-40112', -60, 960, 4200, 610, -70, true, false, 'Harbour Street 8'),
        ('b15', 't4', 'tour', 'Aurora Night Drive', 'Northlight Tours', 'NL-771', -59, 1260, 180, 190, -61, true, false, 'Pickup at the hotel'),
        ('b16', 't6', 'stay', 'Quiet Alley Hotel', 'Hearth Stays', 'HS-38800', -150, 840, 7200, 215, -155, true, false, 'Alley 12, Old Quarter'),
        ('b17', 't7', 'stay', 'Palm Bungalows', 'Hearth Stays', 'HS-31559', -260, 900, 10080, 480, -270, true, false, 'Beach road, south end'),
      ])
    {
      'id': id,
      'tripId': trip,
      'kind': kind,
      'title': title,
      'provider': provider,
      'code': code,
      'start': seedDay(day, minute).toIso8601String(),
      'end': seedDay(day, minute + length).toIso8601String(),
      'cost': cost,
      'cancelBy': cancelDay == null
          ? null
          : seedDay(cancelDay, 1080).toIso8601String(),
      'paid': paid,
      'cancelled': cancelled,
      'address': address,
      'note': '',
    },
];

const _everyone = {
  't1': ['me', 'c-priya', 'c-tom'],
  't2': ['me', 'c-lena'],
  't4': ['me', 'c-priya'],
  't5': ['me'],
  't6': ['me'],
  't7': ['me', 'c-tom', 'c-lena'],
  't8': ['me', 'c-lena'],
};

/// (id, trip, title, category, amount, currency, rate, day, paid by)
final List<Json> seedExpenses = [
  for (final (id, trip, title, category, amount, currency, rate, day, payer)
      in const <
        (String, String, String, String, num, String, double, int, String)
      >[
        ('booking-b1', 't1', 'Outbound to Osaka', 'transport', 412, 'USD', 1, -21, 'me'),
        ('booking-b5', 't1', 'Home from Osaka', 'transport', 398, 'USD', 1, -21, 'me'),
        ('booking-b4', 't1', 'Day trip to Nara', 'transport', 18, 'USD', 1, -9, 'me'),
        ('e1', 't1', 'Garden passes', 'sight', 5400, 'JPY', 0.0067, -6, 'c-priya'),
        ('e2', 't1', 'Travel insurance', 'shopping', 96, 'USD', 1, -14, 'c-tom'),
        ('e3', 't1', 'Pocket wifi', 'shopping', 41.5, 'USD', 1, -3, 'me'),
        ('booking-b6', 't2', 'Outbound to Lisbon', 'transport', 138, 'USD', 1, -12, 'me'),
        ('booking-b11', 't5', 'Outbound to Tromso', 'transport', 264, 'USD', 1, -4, 'me'),
        ('booking-b13', 't4', 'Outbound to Keflavik', 'transport', 246, 'USD', 1, -95, 'me'),
        ('booking-b14', 't4', 'Lava Loft', 'stay', 610, 'USD', 1, -90, 'me'),
        ('booking-b15', 't4', 'Aurora Night Drive', 'sight', 190, 'USD', 1, -80, 'me'),
        ('e4', 't4', 'Fish soup', 'food', 6800, 'ISK', 0.0073, -60, 'c-priya'),
        ('e5', 't4', 'Rental car', 'transport', 228, 'USD', 1, -59, 'c-priya'),
        ('e6', 't4', 'Groceries', 'food', 9200, 'ISK', 0.0073, -59, 'me'),
        ('e7', 't4', 'Wool sweater', 'shopping', 164, 'USD', 1, -58, 'me'),
        ('e8', 't4', 'Last dinner', 'food', 118, 'USD', 1, -57, 'c-priya'),
        ('booking-b16', 't6', 'Quiet Alley Hotel', 'stay', 215, 'USD', 1, -160, 'me'),
        ('e9', 't6', 'Old Quarter Food Walk', 'food', 22, 'USD', 1, -150, 'me'),
        ('e10', 't6', 'Lacquer bowls', 'shopping', 58, 'USD', 1, -148, 'me'),
        ('e11', 't6', 'Noodles all week', 'food', 47.2, 'USD', 1, -146, 'me'),
        ('booking-b17', 't7', 'Palm Bungalows', 'stay', 480, 'USD', 1, -270, 'me'),
        ('e12', 't7', 'Lagoon Island Hop', 'sight', 96, 'USD', 1, -259, 'c-tom'),
        ('e13', 't7', 'Reef Snorkel', 'sight', 54, 'USD', 1, -258, 'c-lena'),
        ('e14', 't7', 'Scooters', 'transport', 88, 'USD', 1, -257, 'c-tom'),
        ('e15', 't7', 'Beach Barbecue', 'food', 73.4, 'USD', 1, -256, 'c-lena'),
        ('e16', 't8', 'Harbour hotel', 'stay', 236, 'EUR', 1.09, -331, 'me'),
        ('e17', 't8', 'Dinners', 'food', 84, 'EUR', 1.09, -329, 'c-lena'),
      ])
    {
      'id': id,
      'tripId': trip,
      'title': title,
      'category': category,
      'cents': (amount * 100).round(),
      'currency': currency,
      'rate': rate,
      'date': seedDay(day, 720).toIso8601String(),
      'paidBy': payer,
      'sharedBy': _everyone[trip],
      'isRepayment': false,
    },
  for (final (id, trip, from, to, cents) in const [
    ('r1', 't7', 'c-lena', 'me', 13639),
    ('r2', 't7', 'c-tom', 'me', 7980),
    ('r3', 't8', 'c-lena', 'me', 8284),
  ])
    {
      'id': id,
      'tripId': trip,
      'title': 'Repayment',
      'category': 'shopping',
      'cents': cents,
      'currency': 'USD',
      'rate': 1,
      'date': seedDay(-240, 600).toIso8601String(),
      'paidBy': from,
      'sharedBy': [to],
      'isRepayment': true,
    },
];
