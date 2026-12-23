import 'package:courseway/core/core.dart';

import 'mock_seed.dart' show iso;

typedef _Reply = (String author, int daysAgo, bool isTeacher, String text);
typedef _Thread = (
  String course,
  int lesson,
  String author,
  int daysAgo,
  int votes,
  int? solvedBy,
  String title,
  String body,
  List<_Reply> replies,
);

const List<_Thread> _threads = [
  (
    'c1',
    2,
    'Alex Morgan',
    2,
    3,
    null,
    'When do I need range()?',
    'The lesson says to loop over items. Is there still a good reason to use '
        'range(len(cities))?',
    [
      (
        'Marcus Obi',
        1,
        true,
        'Rarely. If you need the position as well, enumerate(cities) gives '
            'you both. range is useful when you want to repeat something a '
            'number of times without a list.',
      ),
      ('Yuki Ostrander', 1, false, 'enumerate changed my life, honestly.'),
    ],
  ),
  (
    'c1',
    4,
    'Petra Novell',
    6,
    11,
    0,
    'KeyError although the key is there',
    'I add "Tea" and ask for stock["tea"]. Python says the key is missing.',
    [
      (
        'Marcus Obi',
        5,
        true,
        'Keys are case-sensitive, so "Tea" and "tea" are different. Convert '
            'names with .lower() before you store and look them up.',
      ),
    ],
  ),
  (
    'c1',
    3,
    'Omar Beckett',
    12,
    6,
    0,
    'return or print?',
    'My function prints the right number, but total = with_tax(50) is None.',
    [
      (
        'Grace Tan',
        12,
        false,
        'print shows the value and then it is gone. Use return and print the '
            'result outside of the function.',
      ),
    ],
  ),
  (
    'c0',
    2,
    'Lukas Brandt',
    18,
    9,
    0,
    'Cauliflower marks in my sky',
    'Every sky gets these round blooms. Is it the paper?',
    [
      (
        'Ines Calder',
        17,
        true,
        'Usually it is the timing. A wet brush touched an area that was '
            'already half dry. Stop as soon as the shine is gone, even if the '
            'sky is not perfect.',
      ),
    ],
  ),
  (
    'c0',
    0,
    'Hana Mori',
    30,
    4,
    null,
    'Student or artist quality paint?',
    'Is the difference worth the price for a beginner?',
    [
      (
        'Theo Lindqvist',
        29,
        false,
        'I would spend the money on paper first. Good paper made a bigger '
            'difference for me.',
      ),
    ],
  ),
  (
    'c2',
    2,
    'Sami Haddad',
    4,
    7,
    0,
    'LEFT JOIN gives me duplicate customers',
    'I expected one row per customer, but some appear three times.',
    [
      (
        'Marcus Obi',
        3,
        true,
        'That is correct behaviour: you get one row per order. Group by the '
            'customer if you want a single line, for example with COUNT(o.id).',
      ),
    ],
  ),
  (
    'c2',
    3,
    'Elena Marchetti',
    9,
    2,
    null,
    'COUNT(*) and COUNT(column)',
    'They return different numbers. Which one is right?',
    <_Reply>[],
  ),
  (
    'c5',
    1,
    'Jonas Abara',
    11,
    5,
    0,
    'What if my hands shake?',
    'Breathing helps my voice, but everyone sees my notes tremble.',
    [
      (
        'Dana Whitlock',
        10,
        true,
        'Use small stiff cards instead of a sheet of paper, and rest your '
            'hands on the lectern for the first minute.',
      ),
    ],
  ),
  (
    'c7',
    3,
    'Amara Lisle',
    7,
    8,
    null,
    'They asked for my salary expectation first',
    'Should I refuse to answer, or give a range?',
    [
      (
        'Hana Petrov',
        6,
        true,
        'Both can work. If you know the market, give a justified figure. If '
            'not, ask which range is planned for the role.',
      ),
      ('Diego Farrow', 6, false, 'Asking for the range worked for me.'),
    ],
  ),
  (
    'c3',
    2,
    'Ines Marlowe',
    21,
    3,
    0,
    'How many weights do I need?',
    'My family has nine weights. That feels like too many.',
    [
      (
        'Rafael Nunes',
        20,
        true,
        'Two or three are plenty for most work: regular, semibold and maybe '
            'bold for large headings.',
      ),
    ],
  ),
  (
    'c6',
    3,
    'Caleb Renner',
    5,
    4,
    null,
    'Gross or net burn?',
    'Investors ask for both. Which one goes into the runway?',
    [
      (
        'Leila Farouk',
        4,
        true,
        'Net burn. Gross burn is all spending without income, useful to see '
            'how exposed you are if sales stop.',
      ),
    ],
  ),
];

List<Json> seedThreads() => [
  for (final (i, t) in _threads.indexed)
    {
      'id': 'q$i',
      'courseId': t.$1,
      'lessonId': t.$2 == 0 ? '' : '${t.$1}-${t.$2}',
      'author': t.$3,
      'at': iso(t.$4, 11, i * 4),
      'votes': t.$5,
      'hasVoted': i == 1,
      'solvedBy': t.$6 == null ? null : 'q$i-r${t.$6}',
      'title': t.$7,
      'body': t.$8,
      'replies': [
        for (final (j, r) in t.$9.indexed)
          {
            'id': 'q$i-r$j',
            'author': r.$1,
            'at': iso(r.$2, 16, j * 9),
            'isTeacher': r.$3,
            'text': r.$4,
          },
      ],
    },
];
