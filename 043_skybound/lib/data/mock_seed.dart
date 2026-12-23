import 'package:skybound/core/core.dart';

import '../domain/airport.dart';

const _airlines = [
  ('Meridian Air', 'MD', 'A350-900'),
  ('Coral Wings', 'CW', '787-9'),
  ('Nordlys', 'NL', 'A330neo'),
  ('Aerovia', 'AV', '777-300'),
];

/// Hubs that connect routes, by preference.
const _hubs = ['DXB', 'IST', 'SIN', 'LHR'];

DateTime _day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

final MockSeed mockSeed = {
  'flights': [
    for (final (i, from) in Airport.all.indexed)
      for (final (j, to) in Airport.all.indexed)
        if (from.code != to.code)
          for (final (k, (airline, code, aircraft)) in _airlines.indexed)
            _flight(from, to, i, j, k, airline, code, aircraft),
  ],
  'bookings': [
    _booking(
      'SKY7Q2',
      [
        ('DAC-SIN-0', 1, ['14A', '14B']),
      ],
      ['me', 'noor'],
      total: 742,
      bookedAgo: 33,
    ),
    _booking(
      'LHX4PM',
      [
        ('DAC-LHR-2', 24, ['15A', '15B', '15C']),
        ('LHR-DAC-2', 38, <String>[]),
      ],
      ['me', 'noor', 'ira'],
      total: 2684,
      bookedAgo: 12,
      family: 'flex',
      bags: 1,
    ),
    _booking(
      'NRT9KD',
      [
        ('DAC-NRT-0', 96, ['5A']),
      ],
      ['me'],
      total: 911,
      bookedAgo: 3,
      cabin: 'premium',
    ),
    _booking(
      'DXB2FA',
      [
        ('DAC-DXB-2', -34, ['16F']),
        ('DXB-DAC-2', -29, ['11A']),
      ],
      ['me'],
      total: 588,
      bookedAgo: 71,
    ),
    _booking(
      'IST5RV',
      [
        ('DAC-IST-0', -92, ['9A', '9B']),
        ('IST-DAC-0', -84, ['10D', '10E']),
      ],
      ['me', 'noor'],
      total: 1716,
      bookedAgo: 150,
    ),
    _booking(
      'SYD8LC',
      [
        ('SIN-SYD-0', -170, ['2A']),
      ],
      ['me'],
      total: 1490,
      bookedAgo: 200,
      cabin: 'business',
      family: 'flex',
    ),
    _booking(
      'SIN3HB',
      [
        ('DAC-SIN-2', -174, ['17C']),
      ],
      ['me'],
      total: 296,
      bookedAgo: 200,
      family: 'light',
    ),
    _booking(
      'JFK6WT',
      [
        ('LHR-JFK-0', -300, ['12A']),
      ],
      ['me'],
      total: 544,
      bookedAgo: 340,
      milesUsed: 5000,
    ),
    _booking(
      'CDG1ZE',
      [
        ('LHR-CDG-0', -20, ['18D']),
      ],
      ['me'],
      total: 172,
      bookedAgo: 60,
      refund: 86,
    ),
  ],
  'travellers': [
    _traveller('me', DemoAccount.name, -12400, 'BX0419277', 1430, isMe: true),
    _traveller('noor', 'Noor Hassan', -12030, 'BX0733514', 121),
    _traveller('ira', 'Ira Hassan', -2300, 'BX1190862', 900),
    _traveller('sam', 'Sam Okoye', -9100, '', null),
  ],
  'watches': [
    _watch('w1', 'DAC', 'NRT', 45, 620, 588),
    _watch('w2', 'DAC', 'SYD', 70, 900, 942),
    _watch('w3', 'LHR', 'JFK', 33, 350, 471),
  ],
};

Json _flight(
  Airport from,
  Airport to,
  int i,
  int j,
  int k,
  String airline,
  String code,
  String aircraft,
) {
  final hub = _hubs.firstWhere((h) => h != from.code && h != to.code);
  final isNonstop = k.isEven;
  final km = isNonstop
      ? from.distanceTo(to)
      : from.distanceTo(Airport.of(hub)) + Airport.of(hub).distanceTo(to);
  final minutes = km / 14.5 + 35 + (isNonstop ? k * 4 : 95 + k * 10);
  final base = 70 + km * 0.062 + (isNonstop ? 60 + k * 14 : k * 11);
  return {
    'id': '${from.code}-${to.code}-$k',
    'airline': airline,
    'number': '$code ${200 + i * 70 + j * 7 + k}',
    'from': from.code,
    'to': to.code,
    'departs': (350 + k * 265 + (i * 25 + j * 40) % 120) ~/ 5 * 5,
    'duration': minutes ~/ 5 * 5,
    'stops': isNonstop ? 0 : 1,
    'price': base.roundToDouble(),
    'via': isNonstop ? '' : hub,
    'aircraft': aircraft,
  };
}

const _names = {
  'me': (DemoAccount.name, 'adult'),
  'noor': ('Noor Hassan', 'adult'),
  'ira': ('Ira Hassan', 'child'),
};

Json _booking(
  String id,
  List<(String, int, List<String>)> legs,
  List<String> people, {
  required int total,
  required int bookedAgo,
  String cabin = 'economy',
  String family = 'standard',
  int bags = 0,
  int milesUsed = 0,
  int? refund,
}) => {
  'id': id,
  'legs': [
    for (final (flight, day, seats) in legs)
      {
        'flightId': flight,
        'date': _day(day).toIso8601String(),
        'seats': seats,
        'isCheckedIn': day < 0,
      },
  ],
  'passengers': [
    for (final p in people)
      {'travellerId': p, 'name': _names[p]!.$1, 'type': _names[p]!.$2},
  ],
  'cabin': cabin,
  'family': family,
  'total': total,
  'bookedAt': _day(-bookedAgo).toIso8601String(),
  'bags': bags,
  'hasPriority': family == 'flex',
  'milesUsed': milesUsed,
  'refund': refund,
};

Json _traveller(
  String id,
  String name,
  int bornDay,
  String passport,
  int? expiresIn, {
  bool isMe = false,
}) => {
  'id': id,
  'name': name,
  'birthDate': _day(bornDay).toIso8601String(),
  'passport': passport,
  'passportExpiry': expiresIn == null
      ? null
      : _day(expiresIn).toIso8601String(),
  'isMe': isMe,
};

Json _watch(
  String id,
  String from,
  String to,
  int day,
  int target,
  int start,
) => {
  'id': id,
  'from': from,
  'to': to,
  'date': _day(day).toIso8601String(),
  'target': target,
  'startPrice': start,
};
