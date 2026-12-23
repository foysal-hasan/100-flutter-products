import 'package:kidscount/core/core.dart';

/// Skill, largest number and variant of every level, by world.
const _levels = <String, List<(String, int, int)>>{
  'meadow': [
    ('counting', 5, 0),
    ('shapes', 4, 0),
    ('tracing', 3, 1),
    ('compare', 5, 0),
    ('pairs', 5, 0),
    ('counting', 10, 0),
  ],
  'beach': [
    ('tracing', 6, 4),
    ('patterns', 8, 0),
    ('sequence', 10, 0),
    ('shapes', 8, 0),
    ('compare', 10, 0),
    ('pairs', 10, 0),
  ],
  'forest': [
    ('adding', 5, 0),
    ('tracing', 9, 7),
    ('patterns', 8, 1),
    ('takingAway', 5, 0),
    ('counting', 15, 0),
    ('makeTen', 10, 0),
  ],
  'space': [
    ('adding', 10, 0),
    ('sequence', 20, 0),
    ('takingAway', 10, 0),
    ('patterns', 8, 2),
    ('compare', 15, 0),
    ('adding', 15, 0),
  ],
};

List<Json> _allLevels() {
  var number = 0;
  return [
    for (final world in _levels.entries)
      for (final (skill, max, variant) in world.value)
        {
          'id': 'l${++number}',
          'number': number,
          'world': world.key,
          'skill': skill,
          'max': max,
          'variant': variant,
        },
  ];
}

/// Level, right answers, total, seconds, days ago, hour and tricky tasks.
const _mia = <(int, int, int, int, int, int, List<String>)>[
  (1, 4, 5, 96, 19, 16, ['Count 5']),
  (2, 5, 5, 80, 19, 16, []),
  (1, 5, 5, 71, 17, 9, []),
  (3, 3, 3, 104, 17, 9, []),
  (4, 3, 5, 88, 14, 17, ['Fewer: 4 or 5', 'More: 3 or 2']),
  (4, 5, 5, 74, 13, 17, []),
  (5, 3, 3, 92, 12, 10, []),
  (6, 3, 5, 121, 10, 16, ['Count 9', 'Count 8']),
  (6, 4, 5, 110, 9, 16, ['Count 9']),
  (7, 3, 3, 118, 8, 9, []),
  (8, 4, 5, 95, 6, 17, ['Pattern of 2: next is heart']),
  (6, 5, 5, 90, 5, 17, []),
  (9, 3, 5, 125, 5, 17, ['Missing number 8', 'Missing number 4']),
  (10, 4, 5, 84, 4, 10, ['Find the oval']),
  (9, 3, 5, 117, 3, 16, ['Missing number 6', 'Missing number 9']),
  (11, 5, 5, 79, 3, 16, []),
  (9, 4, 5, 103, 2, 17, ['Missing number 7']),
  (12, 5, 6, 148, 1, 9, []),
  (8, 5, 5, 82, 1, 9, []),
  (13, 3, 5, 129, 0, 7, ['2 + 3', '1 + 4']),
];

const _leo = <(int, int, int, int, int, int, List<String>)>[
  (1, 3, 5, 132, 6, 15, ['Count 4', 'Count 5']),
  (1, 4, 5, 118, 5, 15, ['Count 5']),
  (2, 3, 5, 109, 4, 11, ['Find the triangle', 'Find the square']),
  (2, 4, 5, 98, 2, 15, ['Find the triangle']),
  (3, 2, 3, 140, 1, 15, ['Write 2']),
];

List<Json> _sessions(
  String player,
  List<Json> levels,
  List<(int, int, int, int, int, int, List<String>)> games,
) {
  final now = DateTime.now();
  return [
    for (final (i, g) in games.indexed)
      {
        'id': '${player}_$i',
        'playerId': player,
        'levelId': 'l${g.$1}',
        'skill': levels[g.$1 - 1]['skill'],
        'correct': g.$2,
        'total': g.$3,
        'seconds': g.$4,
        'playedAt': DateTime(
          now.year,
          now.month,
          now.day - g.$5,
          g.$5 == 0 ? 0 : g.$6,
          i,
        ).toIso8601String(),
        'mistakes': g.$7,
      },
  ];
}

Json _sticker(
  String player,
  String sticker, [
  double? x,
  double? y,
  double scale = 1,
]) => {
  'id': '${player}_$sticker',
  'playerId': player,
  'stickerId': sticker,
  'x': x,
  'y': y,
  'scale': scale,
};

final MockSeed mockSeed = () {
  final levels = _allLevels();
  return {
    'players': <Json>[
      {'id': 'mia', 'name': 'Mia', 'animal': 'fox', 'age': 5},
      {'id': 'leo', 'name': 'Leo', 'animal': 'bear', 'age': 4},
    ],
    'levels': levels,
    'sessions': [
      ..._sessions('mia', levels, _mia),
      ..._sessions('leo', levels, _leo),
    ],
    'stickers': [
      _sticker('mia', 'sun', 0.82, 0.16, 1.5),
      _sticker('mia', 'cloud', 0.3, 0.2, 1.2),
      _sticker('mia', 'tree', 0.17, 0.62, 1.6),
      _sticker('mia', 'bunny', 0.55, 0.76),
      _sticker('mia', 'flower', 0.38, 0.86),
      _sticker('mia', 'bee', 0.62, 0.42),
      _sticker('leo', 'sun', 0.5, 0.2, 1.5),
    ],
  };
}();
