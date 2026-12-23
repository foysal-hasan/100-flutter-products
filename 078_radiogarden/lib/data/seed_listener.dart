import 'package:radiogarden/core/core.dart';

import 'seed_programs.dart';
import 'seed_tracks.dart';

DateTime _day(int daysAgo, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
}

final List<Json> seedFollows = [
  {'id': 'r4-c'},
  {'id': 'r1-a'},
  {'id': 'r7-c'},
  {'id': 'r5-b'},
];

final List<Json> seedSongs = [
  for (final (trackId, station, days) in [
    ('t32', 'r4', 0),
    ('t1', 'r1', 1),
    ('t36', 'r7', 2),
    ('t51', 'r9', 4),
    ('t12', 'r2', 6),
    ('t43', 'r6', 9),
    ('t22', 'r3', 13),
  ])
    {
      ...seedTracks.firstWhere((t) => t['id'] == trackId),
      'stationId': station,
      'savedAt': _day(days, 0, 20).toIso8601String(),
    },
];

Json _recording(
  String id,
  String programId,
  DateTime day,
  int minutes, {
  int position = 0,
}) {
  final program = seedPrograms.firstWhere((p) => p['id'] == programId);
  return {
    'id': id,
    'stationId': program['stationId'],
    'programId': programId,
    'title': program['title'],
    'startsAt': day
        .add(Duration(minutes: program['startMinute'] as int))
        .toIso8601String(),
    'durationMinutes': minutes,
    'kbps': 128,
    'positionSeconds': position,
  };
}

final List<Json> seedRecordings = [
  _recording('k1', 'r5-b', _day(-1), 60),
  _recording('k2', 'r4-c', _day(2), 90),
  _recording('k3', 'r1-c', _day(4), 60, position: 1460),
  _recording('k4', 'r6-c', _day(8), 90, position: 5400),
];

/// Two weeks of listening as `station day hour minutes`.
final List<Json> seedSessions = [
  for (final (i, row) in const [
    'r4 0 0 6',
    'r4 1 22 85',
    'r1 1 7 42',
    'r7 1 13 25',
    'r5 2 8 35',
    'r4 2 23 50',
    'r1 3 7 55',
    'r9 3 18 40',
    'r2 4 16 70',
    'r4 4 22 65',
    'r1 5 9 110',
    'r3 5 13 30',
    'r7 6 12 48',
    'r4 6 23 35',
    'r5 7 8 30',
    'r1 8 7 45',
    'r4 8 22 75',
    'r6 9 20 60',
    'r11 10 15 95',
    'r1 11 7 38',
    'r9 12 17 52',
    'r4 13 22 80',
  ].map((r) => r.split(' ')).indexed)
    {
      'id': 'n$i',
      'stationId': row[0],
      'startedAt': _day(int.parse(row[1]), int.parse(row[2])).toIso8601String(),
      'seconds': int.parse(row[3]) * 60,
    },
];

final List<Json> seedAlarms = [
  {
    'id': 'a1',
    'minute': 7 * 60,
    'days': [1, 2, 3, 4, 5],
    'stationId': 'r1',
    'label': 'Work days',
    'isOn': true,
    'fadeSeconds': 60,
  },
  {
    'id': 'a2',
    'minute': 9 * 60 + 30,
    'days': [6, 7],
    'stationId': 'r6',
    'label': 'Slow weekend',
    'isOn': true,
    'fadeSeconds': 120,
  },
  {
    'id': 'a3',
    'minute': 5 * 60 + 15,
    'days': <int>[],
    'stationId': 'r5',
    'label': 'Airport',
    'isOn': false,
    'fadeSeconds': 30,
  },
];
