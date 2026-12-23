import 'package:sleepwell/core/core.dart';

/// Bedtime relative to midnight, minutes in bed, quality, minutes to fall
/// asleep, awakenings, minutes awake, factors and note, latest first.
const _nights = <(int, int, int, int, int, int, List<String>, String)>[
  (
    -55,
    478,
    4,
    12,
    1,
    8,
    ['reading', 'coolRoom'],
    'Read for twenty minutes, phone in the kitchen.',
  ),
  (-20, 450, 3, 35, 2, 22, ['caffeine'], 'Coffee at five was a mistake.'),
  (-75, 505, 5, 9, 0, 0, ['exercise', 'coolRoom'], 'Long walk after dinner.'),
  (35, 398, 2, 48, 3, 35, ['stress', 'screens'], 'Late call, mind racing.'),
  (-40, 470, 4, 14, 1, 6, ['reading'], ''),
  (
    -60,
    495,
    5,
    10,
    0,
    0,
    ['coolRoom', 'bath'],
    'Cool room, slept right through.',
  ),
  (50, 455, 3, 18, 2, 25, ['alcohol', 'lateMeal'], 'Dinner with friends.'),
  (-30, 462, 4, 15, 1, 9, ['exercise'], ''),
  (-10, 430, 3, 22, 4, 30, ['noise'], 'Neighbour was noisy.'),
  (-65, 490, 4, 12, 1, 5, ['bath', 'reading'], 'Stretched before bed.'),
  (-45, 474, 4, 13, 1, 10, ['reading'], ''),
  (20, 415, 2, 40, 2, 28, ['screens', 'caffeine'], 'Worked too late.'),
  (-50, 486, 5, 8, 0, 0, ['exercise', 'reading'], 'New pillow.'),
  (-25, 455, 3, 20, 2, 15, ['lateMeal'], ''),
  (-35, 468, 4, 14, 1, 8, ['coolRoom'], ''),
  (40, 420, 2, 32, 3, 34, ['alcohol', 'screens'], 'Birthday at the bar.'),
  (-15, 448, 3, 28, 1, 12, ['stress'], 'Kept thinking about the review.'),
  (-70, 498, 5, 9, 0, 0, ['bath', 'coolRoom'], ''),
  (-48, 480, 4, 12, 1, 6, ['exercise'], ''),
  (5, 436, 3, 36, 2, 18, ['caffeine', 'screens'], ''),
  (-58, 488, 4, 11, 1, 7, ['reading'], 'Finished the novel.'),
  (30, 440, 3, 16, 3, 32, ['alcohol'], ''),
  (-42, 472, 4, 13, 0, 0, ['coolRoom'], ''),
  (-5, 425, 2, 44, 3, 26, ['stress', 'caffeine'], 'Move-out day tomorrow.'),
  (-62, 492, 5, 10, 0, 0, ['exercise', 'bath'], ''),
  (-28, 458, 4, 17, 1, 9, [], ''),
  (15, 442, 3, 24, 2, 20, ['lateMeal', 'screens'], ''),
  (-52, 484, 4, 12, 1, 8, ['reading'], ''),
];

const _dreams = [
  (
    0,
    'The library on rails',
    'Every shelf was a train carriage. I kept looking for the letter K while the whole building slowed into a station by the sea.',
    4,
    false,
  ),
  (
    2,
    'Flying, badly',
    'I could only fly at knee height. Knew it was a dream, tried to go higher, laughed myself awake.',
    5,
    true,
  ),
  (
    5,
    'Grandmother and the lemon tree',
    'She was watering a tree in the kitchen and told me the fruit was for later.',
    3,
    false,
  ),
  (
    9,
    'Exam without paper',
    'Everyone wrote on their hands. Mine kept washing clean.',
    4,
    false,
  ),
  (12, 'Snow in the office', 'Quiet, ankle deep, nobody minded.', 2, false),
  (
    17,
    'A map that folded wrong',
    'Each fold showed a different city. One of them was home.',
    3,
    false,
  ),
];

/// Before nine in the morning last night may still be running, so the sample
/// data ends the day before.
int get _offset => DateTime.now().hour < 9 ? 1 : 0;

DateTime _at(int daysAgo, [int minutes = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo - _offset, 0, minutes);
}

Json _night(int index) {
  final (bed, inBed, quality, latency, awakenings, awake, factors, note) =
      _nights[index];
  final weekend = _at(index).weekday >= DateTime.saturday;
  final start = _at(index, bed + (weekend ? 35 : 0));
  return {
    'id': 'n$index',
    'bedtime': start.toIso8601String(),
    'wakeTime': start
        .add(Duration(minutes: inBed + (weekend ? 25 : 0)))
        .toIso8601String(),
    'quality': quality,
    'latency': latency,
    'awakenings': awakenings,
    'awakeMinutes': awake,
    'factors': factors,
    'note': note,
  };
}

final MockSeed mockSeed = {
  'nights': [for (var i = 0; i < _nights.length; i++) _night(i)],
  'naps': [
    for (final (daysAgo, minutes, length) in const [
      (3, 14 * 60 + 10, 25),
      (6, 15 * 60, 40),
      (11, 13 * 60 + 30, 20),
      (15, 16 * 60 + 20, 55),
    ])
      {
        'id': 'p$daysAgo',
        'start': _at(daysAgo, minutes).toIso8601String(),
        'minutes': length,
      },
  ],
  'dreams': [
    for (final (daysAgo, title, text, vividness, lucid) in _dreams)
      {
        'id': 'd$daysAgo',
        'date': _at(daysAgo, 7 * 60).toIso8601String(),
        'title': title,
        'text': text,
        'vividness': vividness,
        'lucid': lucid,
      },
  ],
  'routine': [
    for (final (i, (title, minutes)) in const [
      ('Phone on the charger, outside the bedroom', 2),
      ('Warm shower', 12),
      ('Tomorrow on paper, then close the notebook', 5),
      ('Open the window for cool air', 1),
      ('Read something slow', 20),
    ].indexed)
      {'id': 'r$i', 'title': title, 'minutes': minutes, 'position': i},
  ],
  'routinelogs': <Json>[],
};
