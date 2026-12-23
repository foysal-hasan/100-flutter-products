import 'package:wordsmith/core/core.dart';

String _day(int offset, [int hour = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + offset,
    hour,
  ).toIso8601String();
}

Json _review(
  String id,
  int interval,
  int dueIn,
  int learnedDaysAgo, {
  double ease = 2.5,
  int lapses = 0,
}) => {
  'id': id,
  'due': _day(dueIn),
  'firstSeen': _day(-learnedDaysAgo, 8),
  'intervalDays': interval,
  'ease': ease,
  'streak': interval == 0 ? 0 : 3,
  'lapses': lapses,
};

final seedReviews = [
  _review('serendipity', 48, 22, 110, ease: 2.65),
  _review('nostalgia', 41, 30, 96),
  _review('luminous', 33, 12, 90),
  _review('candid', 30, 5, 84),
  _review('eloquent', 28, 0, 80),
  _review('lucid', 26, 9, 77),
  _review('ephemeral', 24, 3, 74),
  _review('apathy', 22, 14, 70),
  _review('laconic', 16, 2, 55),
  _review('mellifluous', 15, 0, 52),
  _review('tenacious', 14, 6, 50),
  _review('translucent', 12, 1, 45),
  _review('quixotic', 11, 4, 40),
  _review('synchronous', 10, -1, 36),
  _review('petrichor', 9, 3, 33),
  _review('benevolent', 8, 0, 30),
  _review('halcyon', 7, 1, 28),
  _review('obfuscate', 6, 0, 24, ease: 2.15, lapses: 2),
  _review('loquacious', 5, 2, 20),
  _review('gossamer', 4, 1, 16),
  _review('ubiquitous', 4, 0, 14),
  _review('perspicacious', 2, 0, 13, ease: 1.9, lapses: 3),
  _review('ameliorate', 2, -1, 11, ease: 2.3, lapses: 1),
  _review('superfluous', 2, 1, 8),
  _review('equivocal', 1, 0, 6, ease: 2.1, lapses: 1),
  _review('malevolent', 1, 1, 4),
];

/// About ten weeks of practice with a few days off.
List<Json> seedDays() {
  const pattern = [6, 24, 18, 0, 31, 22, 15, 27, 20, 12, 0, 9, 25, 19, 33];
  final now = DateTime.now();
  return [
    for (var back = 0; back < 75; back++)
      if (back < 9 || pattern[back * 7 % pattern.length] > 0)
        () {
          final answers = back == 3
              ? 14
              : pattern[back * 7 % pattern.length].clamp(6, 40);
          return {
            'id': Fmt.pattern(
              'yyyy-MM-dd',
              DateTime(now.year, now.month, now.day - back),
            ),
            'answers': answers,
            'correct': (answers * (0.93 - back * 0.003)).round(),
          };
        }(),
  ];
}

final seedLists = [
  {
    'id': 'fav',
    'name': 'Favourites',
    'description': 'Words that sound as good as they mean.',
    'wordIds': [
      'ephemeral',
      'petrichor',
      'halcyon',
      'serendipity',
      'mellifluous',
      'gossamer',
    ],
  },
  {
    'id': 'essay',
    'name': 'Essay vocabulary',
    'description': 'For arguments that need a precise verb.',
    'wordIds': [
      'elucidate',
      'obfuscate',
      'ameliorate',
      'specious',
      'tenable',
      'equivocal',
      'superfluous',
    ],
  },
  {
    'id': 'people',
    'name': 'Describing people',
    'description': 'Character sketches for the novel.',
    'wordIds': [
      'laconic',
      'loquacious',
      'magnanimous',
      'reticent',
      'sanguine',
      'pusillanimous',
      'ebullient',
    ],
  },
  {
    'id': 'exam',
    'name': 'C1 exam, May',
    'description': '',
    'wordIds': [
      'ambivalent',
      'insipid',
      'ubiquitous',
      'vicarious',
      'vociferous',
    ],
  },
];

Json _sentence(String id, String wordId, String text, int day) => {
  'id': id,
  'wordId': wordId,
  'text': text,
  'at': _day(day, 20),
};

final seedSentences = [
  _sentence(
    's1',
    'petrichor',
    'We left the tent open so the petrichor could drift in.',
    -1,
  ),
  _sentence(
    's2',
    'laconic',
    'My grandfather sent laconic postcards: arrived, warm, home Sunday.',
    -2,
  ),
  _sentence(
    's3',
    'obfuscate',
    'The contract seemed written to obfuscate the cancellation fee.',
    -4,
  ),
  _sentence(
    's4',
    'halcyon',
    'Those were halcyon evenings, before any of us owned a phone.',
    -5,
  ),
  _sentence(
    's5',
    'loquacious',
    'The most loquacious member of the choir hums between songs.',
    -8,
  ),
  _sentence(
    's6',
    'tenacious',
    'Ivy is a tenacious tenant; it was here before the house.',
    -11,
  ),
  _sentence(
    's7',
    'ephemeral',
    'He photographs ephemeral things: steam, shadows, queues.',
    -15,
  ),
  _sentence(
    's8',
    'quixotic',
    'Learning the harp at sixty was quixotic and entirely worth it.',
    -21,
  ),
];

Json _quiz(
  String id,
  String mode,
  String source,
  int total,
  List<String> missed,
  int day,
) => {
  'id': id,
  'mode': mode,
  'source': source,
  'total': total,
  'missedIds': missed,
  'at': _day(day, 19),
};

final seedQuizzes = [
  _quiz('q1', 'meaning', 'Whole dictionary', 10, ['specious'], -1),
  _quiz('q2', 'spelling', 'Essay vocabulary', 7, [
    'ameliorate',
    'superfluous',
  ], -3),
  _quiz('q3', 'gap', 'Favourites', 6, [], -4),
  _quiz('q4', 'synonym', 'Describing people', 7, ['sanguine'], -7),
  _quiz('q5', 'meaning', 'Whole dictionary', 10, [
    'equivocal',
    'perspicacious',
    'sycophant',
  ], -10),
  _quiz('q6', 'gap', 'Whole dictionary', 10, ['obfuscate'], -14),
  _quiz('q7', 'spelling', 'Favourites', 5, ['petrichor', 'halcyon'], -18),
];
