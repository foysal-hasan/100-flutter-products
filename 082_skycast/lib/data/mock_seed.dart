import 'package:skycast/core/core.dart';

import 'forecast_generator.dart';
import 'seed_places.dart';

const _saved = ['london', 'dhaka', 'oslo', 'singapore', 'capetown'];

Json _activity(
  String id,
  String name,
  String icon,
  int min,
  int max,
  int wind,
  int rain,
  int hours, [
  String light = 'day',
]) => {
  'id': id,
  'name': name,
  'icon': icon,
  'minCelsius': min,
  'maxCelsius': max,
  'maxWindKmh': wind,
  'maxRainChance': rain,
  'hours': hours,
  'light': light,
};

Json _trip(
  String id,
  String name,
  String cityId,
  int startsIn,
  int nights, [
  List<String> packed = const [],
  List<String> extras = const [],
]) {
  final today = DateTime.now();
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  return {
    'id': id,
    'name': name,
    'cityId': cityId,
    'start': day(startsIn).toIso8601String(),
    'end': day(startsIn + nights).toIso8601String(),
    'packed': packed,
    'extras': extras,
  };
}

final MockSeed mockSeed = {
  'cities': [
    for (final p in seedPlaces)
      {
        'id': p.id,
        'name': p.name,
        'country': p.country,
        'latitude': p.latitude,
        'longitude': p.longitude,
        'offsetMinutes': (p.offset * 60).round(),
        'isSaved': _saved.contains(p.id),
        'position': _saved.contains(p.id) ? _saved.indexOf(p.id) : 0,
      },
  ],
  'forecasts': [
    for (final (i, p) in seedPlaces.indexed)
      generateForecast(
        id: p.id,
        seed: i + 1,
        climate: p.climate,
        offsetMinutes: (p.offset * 60).round(),
      ),
  ],
  'rules': [
    {
      'id': 'r1',
      'cityId': 'dhaka',
      'metric': 'temperature',
      'isAbove': true,
      'threshold': 28,
      'isPaused': false,
    },
    {
      'id': 'r2',
      'cityId': 'london',
      'metric': 'rainChance',
      'isAbove': true,
      'threshold': 60,
      'isPaused': false,
    },
    {
      'id': 'r3',
      'cityId': 'oslo',
      'metric': 'feelsLike',
      'isAbove': false,
      'threshold': -10,
      'isPaused': false,
    },
    {
      'id': 'r4',
      'cityId': 'capetown',
      'metric': 'wind',
      'isAbove': true,
      'threshold': 60,
      'isPaused': true,
    },
  ],
  'activities': [
    _activity('a1', 'Run', 'run', 5, 24, 25, 25, 1),
    _activity('a2', 'Bike ride', 'bike', 10, 28, 20, 15, 2),
    _activity('a3', 'Picnic', 'picnic', 18, 29, 18, 10, 3),
    _activity('a4', 'Stargazing', 'stars', 0, 30, 20, 10, 2, 'night'),
    _activity('a5', 'Dry laundry outside', 'laundry', 12, 40, 30, 15, 4),
    _activity('a6', 'Garden work', 'garden', 8, 27, 28, 30, 2),
  ],
  'trips': [
    _trip(
      't1',
      'Long weekend in Oslo',
      'oslo',
      2,
      3,
      ['Warm coat'],
      ['Ski goggles', 'Travel adapter'],
    ),
    _trip('t2', 'Client visit', 'singapore', 5, 4),
    _trip('t3', 'Summer in Sydney', 'sydney', 24, 12),
    _trip('t4', 'Paris with Mum', 'paris', -20, 4),
  ],
};
