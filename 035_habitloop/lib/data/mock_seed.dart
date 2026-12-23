import 'package:habitloop/core/core.dart';

import 'mock_habits.dart';

const _notes = <int, (int, String)>{
  1: (4, 'Ran in the rain and felt better than on any sunny day.'),
  2: (3, 'Long meetings. Skipped the guitar.'),
  3: (5, 'Cooked for friends, everyone stayed late.'),
  4: (4, ''),
  5: (2, 'Slept badly, everything took twice as long.'),
  6: (4, 'Finished the novel. Need a new one.'),
  7: (4, 'Slow Sunday, exactly right.'),
  8: (3, ''),
  9: (5, 'New distance record: eight kilometres.'),
  10: (3, 'Fine. Nothing to report.'),
  12: (4, 'Good talk with my sister.'),
  13: (2, 'Headache since noon.'),
  14: (4, ''),
  15: (5, 'First full song on the guitar.'),
};

/// Mood follows the run and the early night, so that insights have something to
/// find.
int _mood(int daysAgo) =>
    (ranOn(daysAgo) ? 4 : 3) +
    (daysAgo % 5 == 0 ? 1 : 0) -
    (daysAgo % 4 == 3 ? 1 : 0);

final MockSeed mockSeed = {
  'habits': mockHabits,
  'checkins': [
    for (var i = 1; i <= 48; i++)
      if (i % 11 != 0)
        {
          'id': mockDay(i),
          'day': mockDay(i),
          'mood': _notes[i]?.$1 ?? _mood(i),
          'note': _notes[i]?.$2 ?? '',
        },
  ],
  'pauses': [
    {
      'id': 'p1',
      'start': mockDay(41),
      'end': mockDay(37),
      'reason': 'Weekend at the lake',
    },
  ],
  'challenges': [
    {
      'id': 'c1',
      'habitId': 'h3',
      'title': 'Thirty days of reading',
      'start': mockDay(17),
      'days': 30,
      'goal': 25,
      'reward': 'The illustrated edition',
    },
    {
      'id': 'c2',
      'habitId': 'h6',
      'title': 'Guitar before spring',
      'start': mockDay(10),
      'days': 42,
      'goal': 18,
      'reward': 'New strings',
    },
    {
      'id': 'c3',
      'habitId': 'h4',
      'title': 'Two calm weeks',
      'start': mockDay(30),
      'days': 14,
      'goal': 12,
      'reward': 'A day at the spa',
    },
    {
      'id': 'c4',
      'habitId': 'h5',
      'title': 'Ten early nights',
      'start': mockDay(28),
      'days': 12,
      'goal': 11,
    },
  ],
};
