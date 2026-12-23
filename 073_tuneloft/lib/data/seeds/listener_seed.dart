import 'package:tuneloft/core/core.dart';

final List<Json> playlistSeed = [
  {
    'id': 'p1',
    'name': 'Sunday kitchen',
    'description': 'Onions, brushes, no hurry.',
    'trackIds': ['t20', 't22', 't41', 't10', 't30', 't13'],
  },
  {
    'id': 'p2',
    'name': 'Deep focus',
    'description': 'No words before noon.',
    'trackIds': ['t60', 't61', 't21', 't63', 't50'],
  },
  {
    'id': 'p3',
    'name': 'Late train home',
    'description': 'For the window seat.',
    'trackIds': ['t12', 't03', 't21', 't71', 't33', 't00', 't14'],
  },
  {
    'id': 'p4',
    'name': 'Running, sort of',
    'description': '',
    'trackIds': ['t40', 't51', 't43', 't53', 't42'],
  },
];

/// Favourites repeat more often. Songs and hours follow a fixed pattern so the
/// demo looks the same on every device.
const _rotation = [
  't01', 't12', 't33', 't01', 't71', 't41', 't12', 't22', 't10', 't01', //
  't51', 't30', 't71', 't12', 't03', 't40', 't32', 't11', 't00', 't73',
];
const _hours = [8, 8, 9, 12, 17, 18, 18, 20, 21, 21, 22];

final List<Json> playSeed = [
  for (var i = 0; i < 96; i++)
    () {
      final now = DateTime.now();
      final daysAgo = i ~/ 3 + (i % 7 == 0 ? 2 : 1);
      return {
        'id': 'play$i',
        'trackId': _rotation[(i * 7 + i ~/ 9) % _rotation.length],
        'at': DateTime(
          now.year,
          now.month,
          now.day - daysAgo,
          _hours[i * 5 % _hours.length],
          i * 13 % 60,
        ).toIso8601String(),
      };
    }(),
];
