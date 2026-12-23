import 'package:codekata/core/core.dart';

String _day(int offset, [int hour = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + offset,
    hour,
  ).toIso8601String();
}

Json _recall(
  String id,
  int box,
  int dueIn,
  int seen,
  int correct, {
  bool starred = false,
  String note = '',
}) => {
  'id': id,
  'box': box,
  'due': _day(dueIn),
  'seen': seen,
  'correct': correct,
  'isStarred': starred,
  'note': note,
};

final seedRecalls = [
  _recall('d1', 4, 6, 4, 4),
  _recall('d2', 3, 2, 3, 3),
  _recall(
    'd3',
    0,
    0,
    3,
    1,
    starred: true,
    note: 'const = compile time, final = once at run time.',
  ),
  _recall('d4', 1, 0, 2, 1),
  _recall('d5', 2, 1, 2, 2),
  _recall('p1', 3, 3, 4, 3, starred: true),
  _recall('p2', 5, 20, 5, 5),
  _recall('p3', 4, 9, 4, 4),
  _recall('p5', 0, 0, 2, 0),
  _recall('p6', 2, 0, 3, 2),
  _recall('j1', 1, 0, 3, 1, starred: true),
  _recall('j2', 3, 4, 3, 3),
  _recall('j3', 4, 11, 4, 4),
  _recall(
    'j5',
    0,
    0,
    2,
    0,
    note: 'var is shared by the whole loop. let is new each round.',
  ),
  _recall('j7', 2, 2, 2, 2),
  _recall('s1', 4, 8, 4, 4),
  _recall('s2', 3, 1, 3, 3),
  _recall('s3', 1, 0, 2, 1),
  _recall('s6', 3, 5, 3, 3),
];

Json _attempt(
  String id,
  String code,
  int runs,
  int day, {
  int hints = 0,
  bool solved = true,
}) => {
  'id': id,
  'code': code,
  'updatedAt': _day(-day, 19),
  'runs': runs,
  'hintsUsed': hints,
  'sawSolution': false,
  'solvedAt': solved ? _day(-day, 19) : null,
};

final seedAttempts = [
  _attempt('double-it', 'const double = n => n * 2;', 1, 24),
  _attempt(
    'even-or-odd',
    "function parity(n) {\n  if (n % 2 === 0) {\n    return 'even';\n  }\n  return 'odd';\n}",
    3,
    22,
  ),
  _attempt(
    'count-vowels',
    "function countVowels(text) {\n  let count = 0;\n  for (const c of text) {\n    if ('aeiouAEIOU'.includes(c)) count++;\n  }\n  return count;\n}",
    2,
    17,
  ),
  _attempt(
    'sum-evens',
    'function sumEvens(numbers) {\n  let sum = 0;\n  for (const n of numbers) {\n    if (n % 2 === 0) sum += n;\n  }\n  return sum;\n}',
    2,
    12,
  ),
  _attempt(
    'palindrome',
    "function isPalindrome(text) {\n  const clean = text.toLowerCase().split(' ').join('');\n  return clean === [...clean].reverse().join('');\n}",
    5,
    8,
    hints: 1,
  ),
  _attempt(
    'fizzbuzz',
    "function fizzBuzz(n) {\n  const result = [];\n  for (let i = 1; i <= n; i++) {\n    if (i % 15 === 0) result.push('FizzBuzz');\n    else if (i % 3 === 0) result.push('Fizz');\n    else if (i % 5 === 0) result.push('Buzz');\n    else result.push(i);\n  }\n  return result;\n}",
    4,
    3,
  ),
  _attempt(
    'count-words',
    "function countWords(text) {\n  const counts = {};\n  for (const word of text.split(' ')) {\n    counts[word] = (counts[word] ?? 0) + 1;\n  }\n  return counts;\n}",
    2,
    1,
    hints: 1,
    solved: false,
  ),
];

/// About two months of practice with some days off.
List<Json> seedDays() {
  const answers = [6, 14, 9, 0, 18, 12, 0, 7, 21, 10, 5, 0, 16];
  final now = DateTime.now();
  return [
    for (var back = 0; back < 70; back++)
      if (back < 6 || answers[back * 5 % answers.length] > 0)
        () {
          final n = answers[back * 5 % answers.length].clamp(4, 30);
          final correct = (n * (0.9 - back * 0.003)).round();
          return {
            'id': Fmt.pattern(
              'yyyy-MM-dd',
              DateTime(now.year, now.month, now.day - back),
            ),
            'answers': n,
            'correct': correct,
            'points': correct * 2 + (back % 4 == 3 ? 20 : 0),
          };
        }(),
  ];
}

final seedSnippets = [
  {
    'id': 'sn1',
    'title': 'Dice statistics',
    'updatedAt': _day(-1, 21),
    'code':
        "const counts = {};\nfor (let i = 0; i < 600; i++) {\n  const roll = Math.floor(Math.random() * 6) + 1;\n  counts[roll] = (counts[roll] ?? 0) + 1;\n}\nfor (let side = 1; side <= 6; side++) {\n  console.log(side, '#'.repeat(counts[side] / 5));\n}",
  },
  {
    'id': 'sn2',
    'title': 'Primes below 50',
    'updatedAt': _day(-6, 18),
    'code':
        'const primes = [];\nfor (let n = 2; n < 50; n++) {\n  if (primes.every(p => n % p !== 0)) primes.push(n);\n}\nconsole.log(primes);',
  },
  {
    'id': 'sn3',
    'title': 'Group by first letter',
    'updatedAt': _day(-15, 20),
    'code':
        "const names = ['Ada', 'Alan', 'Grace', 'Guido'];\nconst groups = {};\nfor (const name of names) {\n  const key = name[0];\n  groups[key] = [...(groups[key] ?? []), name];\n}\nconsole.log(groups);",
  },
];

Json _sprint(String id, String track, int correct, int total, int day) => {
  'id': id,
  'track': track,
  'correct': correct,
  'total': total,
  'at': _day(-day, 18),
};

final seedSprints = [
  _sprint('r1', 'All tracks', 11, 13, 1),
  _sprint('r2', 'JavaScript', 7, 9, 4),
  _sprint('r3', 'All tracks', 8, 12, 9),
  _sprint('r4', 'Python', 9, 10, 15),
  _sprint('r5', 'SQL', 6, 9, 26),
];
