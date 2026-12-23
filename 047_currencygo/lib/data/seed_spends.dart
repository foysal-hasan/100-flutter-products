import 'package:currencygo/core/core.dart';

import 'seed_currencies.dart';

final seedNow = DateTime.now();

DateTime dayFromNow(int offset, [int hour = 0]) {
  final date = DateTime(
    seedNow.year,
    seedNow.month,
    seedNow.day + offset,
    hour,
  );
  return offset == 0 && date.isAfter(seedNow) ? seedNow : date;
}

int _spendCount = 0;

Json _spend(
  String trip,
  String title,
  double amount,
  String code,
  String category,
  int day,
  int hour, {
  String paid = 'nomad',
  String note = '',
}) {
  final markup = switch (paid) {
    'bank' => 1.03,
    'cash' => 1.021,
    _ => 1.0,
  };
  return {
    'id': 's${++_spendCount}',
    'tripId': trip,
    'title': title,
    'amount': amount,
    'code': code,
    'usd': (amount / seedRate(code) * markup * 100).round() / 100,
    'category': category,
    'date': dayFromNow(day, hour).toIso8601String(),
    'paidWith': paid,
    'note': note,
  };
}

final List<Json> spendSeed = [
  _spend(
    'japan',
    'Ramen in Shinjuku',
    2900,
    'JPY',
    'food',
    0,
    12,
    paid: 'cash',
  ),
  _spend(
    'japan',
    'Metro day passes',
    1600,
    'JPY',
    'transport',
    0,
    8,
    paid: 'cash',
  ),
  _spend('japan', 'Digital art museum', 7600, 'JPY', 'fun', -1, 14),
  _spend('japan', 'Yakitori alley', 6800, 'JPY', 'food', -1, 19, paid: 'cash'),
  _spend(
    'japan',
    'Convenience store breakfast',
    1240,
    'JPY',
    'food',
    -1,
    8,
    paid: 'cash',
  ),
  _spend(
    'japan',
    'Ceramic tea set',
    6200,
    'JPY',
    'shopping',
    -2,
    15,
    paid: 'bank',
    note: 'Gift for Ana',
  ),
  _spend(
    'japan',
    'Ryokan, two nights',
    57200,
    'JPY',
    'stay',
    -2,
    11,
    note: 'Dinner included',
  ),
  _spend('japan', 'Onsen tax', 600, 'JPY', 'other', -2, 11, paid: 'cash'),
  _spend(
    'japan',
    'Bullet train',
    27700,
    'JPY',
    'transport',
    -3,
    9,
    note: 'Seats 7D and 7E',
  ),
  _spend('japan', 'Station bento', 2360, 'JPY', 'food', -3, 9, paid: 'cash'),
  _spend('japan', 'Observation deck', 4400, 'JPY', 'fun', -4, 17),
  _spend('japan', 'Sushi counter', 11800, 'JPY', 'food', -4, 19, paid: 'bank'),
  _spend(
    'japan',
    'Transit card top-up',
    6000,
    'JPY',
    'transport',
    -4,
    10,
    paid: 'cash',
  ),
  _spend('japan', 'Hotel Asakusa, three nights', 48900, 'JPY', 'stay', -5, 16),
  _spend('japan', 'Airport express', 6140, 'JPY', 'transport', -5, 13),
  _spend('japan', 'Airport coffee', 9.2, 'EUR', 'food', -5, 6),
  _spend('seoul', 'Flights', 289, 'USD', 'transport', -8, 20),
  _spend('lisbon', 'Apartment', 620, 'EUR', 'stay', -96, 15),
  _spend(
    'lisbon',
    'Tram day passes',
    13,
    'EUR',
    'transport',
    -95,
    9,
    paid: 'cash',
  ),
  _spend('lisbon', 'Custard tarts', 11.5, 'EUR', 'food', -95, 11, paid: 'cash'),
  _spend('lisbon', 'Fado dinner', 96, 'EUR', 'food', -94, 21),
  _spend('lisbon', 'Train to Porto', 64, 'EUR', 'transport', -92, 8),
  _spend('lisbon', 'Cellar tour', 44, 'EUR', 'fun', -91, 15),
  _spend('lisbon', 'Tile workshop', 78, 'EUR', 'fun', -90, 10, paid: 'bank'),
  _spend('lisbon', 'Market lunch', 38, 'EUR', 'food', -89, 13, paid: 'cash'),
];
