import 'package:lingoleap/core/core.dart';

import 'content_stories.dart';
import 'content_units.dart';
import 'content_words.dart';

DateTime _day(int daysAgo, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
}

/// Number of lessons the demo learner has finished.
const _finished = 7;

List<Json> _words() => [
  for (final (lesson, content) in lessonContent.indexed)
    for (final (i, line) in content.$4.trim().split('\n').indexed)
      () {
        final [es, en, article, example, translation, note] = line.split('|');
        return {
          'id': 'w$lesson-$i',
          'lessonId': 'l$lesson',
          'es': es,
          'en': en,
          'article': article,
          'example': example,
          'exampleEn': translation,
          'note': note,
        };
      }(),
];

/// Older lessons are remembered better; every fourth word is due.
List<Json> _memories() => [
  for (var lesson = 0; lesson < _finished; lesson++)
    for (var i = 0; i < 5; i++)
      () {
        final n = lesson * 5 + i;
        final stage = (5 - lesson ~/ 2 - n % 3).clamp(1, 5);
        final seen = stage * 2 + n % 4;
        return {
          'id': 'w$lesson-$i',
          'stage': stage,
          'dueAt': _day(
            n % 4 == 0 ? 1 : -(1 + n % 6),
            9,
          ).toUtc().toIso8601String(),
          'seen': seen,
          'correct': (seen - n % 3).clamp(1, seen),
          'starred': n % 9 == 2,
          'note': n == 2 ? 'Remember: el agua fría, not la agua.' : '',
        };
      }(),
];

/// `days ago, hour, kind, ref, title, xp, correct, total, seconds`.
const _log = [
  (0, 8, 'practice', '', 'Word review', 9, 9, 10, 148),
  (1, 19, 'lesson', 'l6', 'Café', 14, 11, 12, 231),
  (1, 7, 'practice', '', 'Word review', 10, 10, 10, 132),
  (2, 20, 'story', 'story-u1', 'El perro de Lucía', 12, 3, 3, 164),
  (2, 18, 'practice', '', 'Weak words', 8, 8, 10, 171),
  (3, 21, 'lesson', 'l5', 'Transport', 13, 10, 12, 262),
  (4, 8, 'practice', '', 'Word review', 10, 10, 10, 119),
  (5, 18, 'lesson', 'l4', 'Places', 15, 12, 12, 214),
  (6, 12, 'practice', '', 'Word review', 7, 7, 10, 186),
  (8, 19, 'checkpoint', 'u1', 'First words', 25, 11, 12, 243),
  (8, 18, 'lesson', 'l3', 'Animals', 15, 12, 12, 205),
  (9, 20, 'practice', '', 'Starred words', 6, 6, 6, 88),
  (10, 7, 'lesson', 'l2', 'Food', 12, 9, 12, 287),
  (11, 19, 'practice', '', 'Word review', 10, 10, 10, 141),
  (12, 21, 'lesson', 'l1', 'People', 13, 10, 12, 254),
  (13, 18, 'lesson', 'l0', 'Greetings', 14, 11, 12, 276),
];

List<Json> _sessions() => [
  for (final (i, s) in _log.indexed)
    {
      'id': 's$i',
      'kind': s.$3,
      'refId': s.$4,
      'title': s.$5,
      'at':
          (i == 0
                  ? DateTime.now().subtract(const Duration(minutes: 40))
                  : _day(s.$1, s.$2, 12 + i))
              .toUtc()
              .toIso8601String(),
      'xp': s.$6,
      'correct': s.$7,
      'total': s.$8,
      'seconds': s.$9,
      'mistakes': [
        for (var m = 0; m < s.$8 - s.$7; m++)
          [
            {
              'prompt': 'What does "el queso" mean?',
              'response': 'milk',
              'answer': 'cheese',
              'wordId': 'w2-4',
            },
            {
              'prompt': 'please',
              'response': 'por favol',
              'answer': 'por favor',
              'wordId': 'w0-2',
            },
            {
              'prompt': 'La _____ es doctora.',
              'response': 'hombre',
              'answer': 'mujer',
              'wordId': 'w1-1',
            },
          ][m % 3],
      ],
    },
];

const _rivals = [
  ('Noor Halvorsen', 'Spanish', 41, [48, 52, 35, 60, 44, 30, 55]),
  ('Theo Lindqvist', 'Italian', 12, [30, 44, 38, 26, 40, 52, 20]),
  ('Mirela Kovan', 'Spanish', 88, [32, 28, 41, 25, 36, 30, 44]),
  ('Jonas Abara', 'German', 5, [20, 35, 18, 32, 24, 45, 38]),
  ('Sana Whitlock', 'French', 23, [22, 18, 30, 21, 26, 15, 35]),
  ('Diego Farrow', 'Portuguese', 9, [15, 25, 12, 22, 30, 28, 10]),
  ('Yuki Ostrander', 'Spanish', 16, [18, 12, 20, 15, 22, 18, 25]),
  ('Amara Lisle', 'Japanese', 3, [10, 20, 0, 18, 12, 24, 16]),
  ('Petra Novell', 'Spanish', 7, [12, 0, 16, 10, 14, 0, 20]),
  ('Caleb Renner', 'Korean', 2, [8, 10, 0, 12, 0, 16, 10]),
  ('Ines Marlowe', 'French', 1, [0, 12, 8, 0, 10, 14, 0]),
  ('Rory Tamm', 'Spanish', 0, [5, 0, 0, 10, 0, 8, 0]),
];

final MockSeed mockSeed = {
  'units': unitContent,
  'lessons': [
    for (final (i, l) in lessonContent.indexed)
      {'id': 'l$i', 'unitId': l.$1, 'title': l.$2, 'icon': l.$3},
  ],
  'words': _words(),
  'stories': storyContent,
  'memories': _memories(),
  'sessions': _sessions(),
  'rivals': [
    for (final (i, r) in _rivals.indexed)
      {
        'id': 'r$i',
        'name': r.$1,
        'learning': r.$2,
        'streak': r.$3,
        'dailyXp': r.$4,
      },
  ],
  'learners': [
    {
      'id': 'me',
      'hearts': 4,
      'heartsUpdatedAt': DateTime.now()
          .subtract(const Duration(minutes: 9))
          .toUtc()
          .toIso8601String(),
      'gems': 145,
      'freezes': 1,
      'boosts': 0,
      'completed': [for (var i = 0; i < _finished; i++) 'l$i'],
      'stories': ['story-u1'],
      'xpByDay': {
        for (var i = 0; i < 14; i++)
          if (i != 7)
            _isoDay(i): _log
                .where((s) => s.$1 == i)
                .fold<int>(0, (sum, s) => sum + s.$6),
      },
      'frozenDays': [_isoDay(7)],
      'claimed': [
        'medal:streak:1',
        'medal:scholar:1',
        'medal:scholar:2',
        'medal:collector:1',
        'medal:sharp:1',
        'medal:xp:1',
        'medal:reader:1',
      ],
      'readNotices': <String>[],
    },
  ],
};

String _isoDay(int daysAgo) => Fmt.pattern('y-MM-dd', _day(daysAgo));
