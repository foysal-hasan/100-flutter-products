import 'dart:math' as math;

import 'package:stridemap/core/core.dart';

final MockSeed mockSeed = {
  'runs': [
    _run(1, 'Riverside loop', 'easy', 1, 6.2, 341, route: 1, effort: 2),
    _run(
      2,
      'Shake-out before work',
      'recovery',
      2,
      4.1,
      378,
      route: 3,
      shoe: 2,
      effort: 1,
      notes: 'Legs heavy for the first kilometre, fine afterwards.',
    ),
    _run(
      3,
      'Tempo by the canal',
      'tempo',
      4,
      8.4,
      301,
      shoe: 3,
      effort: 4,
      notes: 'Held back early and finished strong.',
    ),
    _run(4, 'Harbour out and back', 'easy', 6, 5.4, 335, route: 2),
    _run(
      5,
      'Sunday long run',
      'long',
      8,
      15.6,
      348,
      effort: 4,
      notes: 'New longest since spring. Took water at kilometre 9.',
    ),
    _run(6, 'Lunch break dash', 'tempo', 10, 3.2, 292, shoe: 3, effort: 4),
    _run(7, 'Hill repeats', 'intervals', 12, 7.1, 338, shoe: 3, effort: 5),
    _run(8, 'Riverside loop', 'easy', 14, 6.2, 349, route: 1, effort: 2),
    _run(9, 'Old town explorer', 'long', 16, 12.2, 352),
    _run(10, 'Misty morning', 'easy', 18, 5.8, 344, shoe: 2, effort: 2),
    _run(
      11,
      '6 x 800 m on the track',
      'intervals',
      20,
      8.0,
      316,
      shoe: 3,
      effort: 5,
    ),
    _run(
      12,
      'Half marathon rehearsal',
      'long',
      23,
      18.3,
      354,
      effort: 4,
      notes: 'Practised fuelling every 40 minutes.',
    ),
    _run(13, 'Harbour out and back', 'easy', 25, 5.4, 342, route: 2),
    _run(14, 'Park laps', 'recovery', 27, 4.6, 384, shoe: 2, effort: 1),
    _run(15, 'Riverside loop', 'tempo', 29, 6.2, 318, route: 1, effort: 4),
    _run(16, 'Windy out and back', 'easy', 31, 7.5, 357, effort: 3),
    _run(
      17,
      'Millbrook 10K',
      'race',
      36,
      10.0,
      306,
      shoe: 3,
      effort: 5,
      notes: 'Personal best. Crowd on the last bend was brilliant.',
    ),
    _run(18, 'Easy shuffle', 'recovery', 38, 4.0, 392, shoe: 2, effort: 1),
    _run(19, 'Forest trail', 'long', 41, 13.1, 371, route: 4, effort: 4),
    _run(20, 'Harbour out and back', 'easy', 44, 5.4, 351, route: 2),
    _run(21, 'Track pyramid', 'intervals', 47, 7.0, 324, shoe: 3, effort: 5),
    _run(22, 'Riverside loop', 'easy', 50, 6.2, 358, route: 1),
    _run(23, 'Coffee run with friends', 'easy', 53, 6.8, 372, effort: 2),
    _run(24, 'Treadmill, storm outside', 'easy', 55, 5.0, 340, manual: true),
    _run(25, 'Forest trail', 'long', 58, 13.1, 379, route: 4, effort: 4),
    _run(26, 'First run back', 'easy', 63, 3.5, 390, effort: 3),
  ],
  'shoes': [
    {
      'id': 'shoe1',
      'name': 'Cloudstep 3',
      'brand': 'Aerlo',
      'color': 0xFFF97316,
      'startKm': 432,
      'limitKm': 650,
    },
    {
      'id': 'shoe2',
      'name': 'Drift Max',
      'brand': 'Norvik',
      'color': 0xFF3B82F6,
      'startKm': 120,
      'limitKm': 800,
    },
    {
      'id': 'shoe3',
      'name': 'Volt Racer',
      'brand': 'Aerlo',
      'color': 0xFFA3E635,
      'startKm': 60,
      'limitKm': 400,
    },
    {
      'id': 'shoe4',
      'name': 'Pathfinder GT',
      'brand': 'Terrano',
      'color': 0xFF8B5CF6,
      'startKm': 712,
      'limitKm': 700,
      'retired': true,
    },
  ],
  'routes': [
    _route(1, 'Riverside loop', 'Millbrook', 6.2, 38, 'Paved', true),
    _route(2, 'Harbour out and back', 'Old Harbour', 5.4, 12, 'Paved', true),
    _route(3, 'Station park', 'Millbrook', 4.0, 21, 'Mixed', false),
    _route(4, 'Forest trail', 'Fernhill', 13.1, 184, 'Trail', false),
    _route(5, 'Lighthouse coast path', 'Cape Arden', 9.8, 96, 'Trail', false),
  ],
  'workouts': [
    _workout(1, -6, 'easy', 5),
    _workout(2, -4, 'tempo', 8, pace: 305),
    _workout(3, -3, 'intervals', 7, note: '8 x 400 m, 90 s jog between'),
    _workout(4, -2, 'recovery', 4),
    _workout(5, -1, 'easy', 6),
    _workout(
      6,
      0,
      'tempo',
      6,
      pace: 300,
      note: '1 km warm-up, 4 km steady, 1 km easy',
    ),
    _workout(7, 1, 'recovery', 4),
    _workout(8, 3, 'long', 14, pace: 350),
    _workout(9, 5, 'easy', 6),
    _workout(10, 6, 'intervals', 8, note: '5 x 1 km, 2 min jog between'),
    _workout(11, 8, 'easy', 5),
    _workout(12, 10, 'easy', 3, note: 'Two short pick-ups at race pace'),
  ],
  'races': [
    _race(1, 'Lakeside 10K', 'Fernhill', 12, 10, 3000),
    _race(2, 'Harbour Half', 'Old Harbour', 47, 21.1, 6900),
    _race(3, 'Millbrook 10K', 'Millbrook', -36, 10, 3120, result: 'run17'),
  ],
};

DateTime _day(int offset, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, hour, minute);
}

Json _run(
  int n,
  String title,
  String type,
  int daysAgo,
  double km,
  int pace, {
  int shoe = 1,
  int effort = 3,
  int? route,
  String notes = '',
  bool manual = false,
}) {
  final splits = manual
      ? const <int>[]
      : [for (var i = 0; i < km.floor(); i++) pace + (i * 7 + n * 5) % 19 - 9];
  final covered = manual ? 0 : km.floor();
  final seed = route == null ? n + 20 : route * 11;
  return {
    'id': 'run$n',
    'title': title,
    'type': type,
    'startedAt': _day(-daysAgo, 6 + n % 12, n * 7 % 60).toIso8601String(),
    'distanceKm': km,
    'seconds':
        splits.fold<int>(0, (a, b) => a + b) + ((km - covered) * pace).round(),
    'splits': splits,
    'elevation': manual
        ? const <int>[]
        : [
            for (var i = 0; i <= km.floor() * 3; i++)
              (28 +
                      10 * math.sin(i / 3 + seed) +
                      (type == 'intervals' ? 9 : 4) * math.cos(i / 1.6))
                  .round(),
          ],
    'routeSeed': seed,
    'routeId': route == null ? null : 'route$route',
    'shoeId': 'shoe$shoe',
    'effort': effort,
    'heartRate': 122 + effort * 9 + n % 5,
    'notes': notes,
    'isManual': manual,
  };
}

Json _route(
  int n,
  String name,
  String area,
  double km,
  int gain,
  String surface,
  bool favorite,
) => {
  'id': 'route$n',
  'name': name,
  'area': area,
  'distanceKm': km,
  'elevationGain': gain,
  'surface': surface,
  'seed': n * 11,
  'favorite': favorite,
};

Json _workout(
  int n,
  int offset,
  String type,
  double km, {
  int? pace,
  String note = '',
}) => {
  'id': 'workout$n',
  'date': _day(offset).toIso8601String(),
  'type': type,
  'distanceKm': km,
  'targetPace': pace,
  'note': note,
};

Json _race(
  int n,
  String name,
  String location,
  int offset,
  double km,
  int target, {
  String? result,
}) => {
  'id': 'race$n',
  'name': name,
  'location': location,
  'date': _day(offset, 9).toIso8601String(),
  'distanceKm': km,
  'targetSeconds': target,
  'resultRunId': result,
};
