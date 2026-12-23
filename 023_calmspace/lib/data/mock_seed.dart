import 'package:calmspace/core/core.dart';

import 'course_seed.dart';
import 'session_seed.dart';

String _at(int daysAgo, int hour, [int minute = 20]) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day - daysAgo);
  final planned = DateTime(day.year, day.month, day.day, hour, minute);
  return (planned.isAfter(now)
          ? day.add(now.difference(day) * (hour / 24))
          : planned)
      .toIso8601String();
}

/// Days ago, hour, session, mood before and after.
const _practices = [
  (0, 7, 'Morning Light', 3, 4),
  (1, 21, 'Slow Evening', 2, 4),
  (2, 13, 'Quiet the Storm', 2, 3),
  (3, 20, 'Gentle Company', 2, 4),
  (4, 7, 'Morning Light', 3, 4),
  (5, 18, 'Open Sky', 4, 5),
  (6, 12, 'Ten-Minute Reset', 3, 3),
  (8, 21, 'Loving-Kindness', 3, 4),
  (9, 13, 'Three-Minute Pause', 2, 2),
  (10, 7, 'Morning Light', 3, 3),
  (11, 22, 'Harbour at Night', 2, 4),
  (12, 21, 'Slow Evening', 3, 4),
  (13, 12, 'Quiet the Storm', 1, 3),
  (14, 19, 'Gentle Company', 2, 3),
  (17, 7, 'First Sit', 3, 4),
  (18, 22, 'Harbour at Night', 3, 5),
  (20, 13, 'Before the Meeting', 2, 3),
  (22, 18, 'Loving-Kindness', 4, 4),
  (24, 21, 'Letting Go of Today', 2, 3),
  (27, 12, 'Quiet the Storm', 2, 4),
  (30, 7, 'Three-Minute Pause', 3, 3),
];

/// Days ago, hour, level, feelings, note.
const _checkIns = [
  (0, 7, 3, ['tired'], 'Slept late, but the light was lovely.'),
  (1, 20, 2, ['anxious', 'tired'], 'Deadline moved up.'),
  (2, 12, 2, ['anxious'], ''),
  (3, 19, 2, ['low'], 'Missing home a bit.'),
  (4, 8, 4, ['content'], ''),
  (5, 18, 4, ['content'], 'Long walk by the canal.'),
  (6, 11, 3, ['scattered'], ''),
  (8, 20, 3, ['tired'], ''),
  (9, 13, 2, ['anxious', 'scattered'], 'Three meetings back to back.'),
  (10, 8, 3, ['content'], ''),
  (11, 21, 2, ['tired'], ''),
  (13, 12, 1, ['anxious', 'low'], 'Bad news about the flat.'),
  (14, 19, 3, ['low'], ''),
  (16, 9, 3, ['scattered'], ''),
  (18, 21, 4, ['content', 'tired'], 'Dinner with Lena.'),
];

const _journal = [
  (
    1,
    21,
    'What can wait until tomorrow?',
    'The slides. Nobody will read them before noon anyway.',
  ),
  (
    3,
    20,
    'What did you notice?',
    'My shoulders dropped somewhere around the third breath. I had not known they were up.',
  ),
  (
    5,
    19,
    'What are you grateful for today?',
    'The canal, the bakery that was still open, and an afternoon without a single alert.',
  ),
  (
    8,
    21,
    'Who made your day lighter?',
    'Sam, who sent a photo of the dog wearing a hat.',
  ),
  (
    11,
    22,
    'What did you notice?',
    'Counting boats worked better than counting breaths.',
  ),
  (
    13,
    13,
    'What would you tell a friend who felt like this?',
    'That it is allowed to be a hard week, and that the flat is not the only flat.',
  ),
  (
    18,
    22,
    'What are you grateful for today?',
    'Lena laughing so hard she had to put down her fork.',
  ),
];

Json _session(String title) =>
    sessionSeed.firstWhere((s) => s['title'] == title);

final MockSeed mockSeed = {
  'meditations': sessionSeed,
  'guides': guideSeed,
  'courses': courseSeed,
  'sittings': [
    for (final (daysAgo, hour, title, before, after) in _practices)
      {
        'id': 's$daysAgo',
        'title': title,
        'date': _at(daysAgo, hour),
        'minutes': _session(title)['minutes'],
        'meditationId': _session(title)['id'],
        'before': before,
        'after': after,
      },
    for (final (lesson, daysAgo) in const [(0, 7), (1, 5), (2, 2)])
      {
        'id': 'sc$lesson',
        'title': (courseSeed.first['lessons'] as List<Json>)[lesson]['title'],
        'date': _at(daysAgo, 8),
        'minutes':
            (courseSeed.first['lessons'] as List<Json>)[lesson]['minutes'],
        'courseId': 'c1',
        'lesson': lesson,
      },
    {'id': 'sb1', 'title': 'Box breathing', 'date': _at(2, 16), 'minutes': 4},
    {
      'id': 'sb2',
      'title': '4-7-8 breathing',
      'date': _at(12, 23),
      'minutes': 3,
    },
  ],
  'checkins': [
    for (final (daysAgo, hour, level, feelings, note) in _checkIns)
      {
        'id': 'k$daysAgo',
        'date': _at(daysAgo, hour, 5),
        'level': level,
        'feelings': feelings,
        'note': note,
      },
  ],
  'journal': [
    for (final (daysAgo, hour, prompt, text) in _journal)
      {
        'id': 'j$daysAgo',
        'date': _at(daysAgo, hour, 45),
        'prompt': prompt,
        'text': text,
        'sittingId': _practices.any((p) => p.$1 == daysAgo)
            ? 's$daysAgo'
            : null,
      },
  ],
  'patterns': [
    {
      'id': 'px1',
      'label': 'Night train',
      'benefit': 'My rhythm for falling asleep',
      'seconds': [4, 2, 6, 2],
    },
  ],
  'timers': [
    {'id': 't1', 'name': 'Morning sit', 'minutes': 10, 'interval': 5},
    {'id': 't2', 'name': 'Sunday silence', 'minutes': 25, 'interval': 10},
  ],
};
