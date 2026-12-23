import 'package:plantora/core/core.dart';

String daysAgo(int days, {int hour = 9}) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour).toIso8601String();
}

final List<Json> spaceSeed = [
  {'id': 'sp1', 'name': 'Living room', 'light': 2, 'humidity': 2},
  {'id': 'sp2', 'name': 'Bathroom', 'light': 2, 'humidity': 3},
  {'id': 'sp3', 'name': 'South window', 'light': 3, 'humidity': 1},
  {'id': 'sp4', 'name': 'Hallway', 'light': 1, 'humidity': 1},
];

Json _plant(
  String id,
  String speciesId,
  String nickname,
  String spaceId,
  int potCm,
  int acquired,
) => {
  'id': id,
  'speciesId': speciesId,
  'nickname': nickname,
  'spaceId': spaceId,
  'potCm': potCm,
  'acquiredAt': daysAgo(acquired),
  'snoozed': <String, dynamic>{},
};

final List<Json> gardenSeed = [
  _plant('g1', 'pl1', 'Monty', 'sp1', 24, 610),
  _plant('g2', 'pl4', 'Franny', 'sp2', 17, 240),
  _plant('g3', 'pl2', 'Slim', 'sp4', 17, 410),
  _plant('g4', 'pl6', 'Orbit', 'sp1', 14, 95),
  _plant('g5', 'pl7', 'Doctor', 'sp3', 12, 330),
  _plant('g6', 'pl5', 'Rapunzel', 'sp4', 12, 180),
  _plant('g7', 'pl9', 'Lily', 'sp1', 17, 75),
  _plant('g8', 'pl15', 'Athena', 'sp3', 24, 150),
];

/// Days before today, per plant and kind.
const _log = {
  'g1': {
    'water': [10, 20, 29, 37, 45, 53, 61],
    'feed': [55, 78],
  },
  'g2': {
    'water': [8, 13, 18, 23, 28, 32, 36, 40, 44, 48],
    'feed': [40, 75],
  },
  'g3': {
    'water': [22, 50, 72, 93],
    'feed': [50],
  },
  'g4': {
    'water': [3, 6, 9, 12, 15, 19, 24, 29, 34],
    'mist': [4, 7, 10, 13],
    'feed': [20],
  },
  'g5': {
    'water': [12, 38, 60, 81],
    'feed': [45],
  },
  'g6': {
    'water': [15, 27, 37, 47, 57],
    'feed': [35],
  },
  'g7': {
    'water': [8, 16, 23, 30, 36, 42, 48],
    'mist': [1, 4, 8],
    'feed': [30],
  },
  'g8': {
    'water': [6, 19, 30, 40, 50],
    'feed': [32],
  },
};

final List<Json> careEventSeed = [
  for (final MapEntry(key: plantId, value: kinds) in _log.entries)
    for (final MapEntry(key: kind, value: days) in kinds.entries)
      for (final day in days)
        {
          'id': 'e-$plantId-$kind-$day',
          'plantId': plantId,
          'kind': kind,
          'at': daysAgo(day),
        },
];

Json _entry(String plantId, int days, num height, int health, String note) => {
  'id': 'j-$plantId-$days',
  'plantId': plantId,
  'at': daysAgo(days, hour: 18),
  'heightCm': height,
  'health': health,
  'note': note,
};

final List<Json> journalSeed = [
  _entry('g1', 9, 96, 5, 'Fourth leaf with inner holes. Tied it to the pole.'),
  _entry('g1', 64, 88, 4, 'New leaf unrolling, still pale green.'),
  _entry('g1', 130, 79, 4, 'Moved half a metre closer to the window.'),
  _entry('g1', 210, 66, 3, 'Repotted last month, sulking a little.'),
  _entry('g1', 320, 58, 4, 'First split leaf!'),
  _entry('g2', 12, 41, 3, 'A few brown fronds at the bottom, cut them off.'),
  _entry('g2', 90, 38, 4, 'Loves the bathroom.'),
  _entry('g4', 5, 27, 2, 'Lower leaves are turning yellow.'),
  _entry('g4', 50, 26, 4, 'Praying every evening.'),
  _entry('g5', 45, 22, 4, 'Two pups at the base.'),
  _entry('g6', 20, 74, 4, 'Reached the coat rack.'),
  _entry('g8', 30, 118, 4, 'Small white buds on two branches.'),
];
