import 'dart:math';

import 'package:quizarena/core/core.dart';

import '../domain/duel.dart';
import '../domain/question.dart';
import '../domain/scoring.dart';
import 'mappers.dart';
import 'question_bank.dart';
import 'seed_quizzes.dart';

String _ago({int days = 0, int hours = 0, int minutes = 0}) => DateTime.now()
    .subtract(Duration(days: days, hours: hours, minutes: minutes))
    .toUtc()
    .toIso8601String();

/// Noon [days] ago, so a game stays on its calendar day.
String _noon(int days) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day - days,
    12,
    5,
  ).toUtc().toIso8601String();
}

/// Places the right answer at a varying position.
Json questionJson(String id, String category, String line, int slot) {
  final [difficulty, text, right, a, b, c, explanation] = line.split('|');
  return {
    'id': id,
    'category': category,
    'difficulty': difficulty,
    'text': text,
    'options': [a, b, c]..insert(slot % 4, right),
    'answer': slot % 4,
    'explanation': explanation,
  };
}

final List<Json> _bank = [
  for (final MapEntry(key: category, value: lines) in questionBank.entries)
    for (final (i, line) in lines.trim().split('\n').indexed)
      questionJson('$category-$i', category, line, i * 7 + category.length),
];

final List<Question> _questions = _bank.map(questionFromJson).toList();

/// `days ago, mode, category or empty, wrong answers`.
const _games = [
  (1, 'daily', '', 1),
  (1, 'quick', 'technology', 0),
  (2, 'daily', '', 2),
  (2, 'survival', '', 3),
  (3, 'daily', '', 1),
  (3, 'quick', 'geography', 1),
  (4, 'daily', '', 0),
  (5, 'quick', 'history', 2),
  (6, 'quick', 'science', 1),
  (7, 'survival', '', 3),
  (8, 'quick', 'arts', 3),
  (9, 'daily', '', 2),
  (10, 'quick', 'sports', 2),
  (11, 'quick', 'technology', 1),
  (13, 'quick', '', 0),
  (15, 'survival', '', 3),
  (17, 'quick', 'geography', 0),
  (20, 'quick', 'science', 2),
];

Json _game(int index) {
  final (days, mode, category, wrong) = _games[index];
  final random = Random(index + 3);
  final now = DateTime.now();
  final pool =
      _questions
          .where((q) => category.isEmpty || q.category.name == category)
          .toList()
        ..shuffle(random);
  final questions = switch (mode) {
    'daily' => dailyQuestions(
      _questions,
      DateTime(now.year, now.month, now.day - days),
    ),
    'survival' => pool.take(12 + index % 5).toList(),
    _ => pool.take(5).toList(),
  };
  final misses = mode == 'survival'
      ? {4, questions.length - 4, questions.length - 1}
      : {for (var i = 0; i < wrong; i++) (i * 2 + 1) % questions.length};
  var streak = 0;
  return {
    'id': 'g$index',
    'mode': mode,
    'label': switch (mode) {
      'daily' => 'Daily challenge',
      'survival' => 'Survival',
      _ => category.isEmpty ? 'Mixed' : questions.first.category.label,
    },
    'category': category.isEmpty ? null : category,
    'refId': '',
    'playedAt': _noon(days),
    'seconds': questions.length * (6 + index % 4),
    'answers': [
      for (final (i, q) in questions.indexed)
        () {
          final isCorrect = !misses.contains(i);
          final points = isCorrect
              ? answerPoints(
                  difficulty: q.difficulty,
                  secondsLeft: 8 + random.nextInt(9),
                  secondsTotal: 20,
                  streak: streak,
                )
              : 0;
          streak = isCorrect ? streak + 1 : 0;
          return {
            'questionId': q.id,
            'picked': isCorrect ? q.answer : (q.answer + 1) % 4,
            'isCorrect': isCorrect,
            'points': points,
          };
        }(),
    ],
  };
}

const _rivals = [
  (
    'Mira Solano',
    'Never bet against me on maps',
    0.86,
    'geography',
    48200,
    true,
  ),
  ('Theo Lindqvist', 'History repeats, so do I', 0.80, 'history', 41950, true),
  ('Anika Rao', 'One more round', 0.76, 'arts', 36400, true),
  (
    'Jonas Weller',
    'Here for the sports questions',
    0.62,
    'sports',
    21300,
    false,
  ),
  (
    'Priya Banerjee',
    'Periodic table enthusiast',
    0.83,
    'science',
    39100,
    false,
  ),
  ('Kofi Mensah', 'Learning something daily', 0.66, 'geography', 18750, true),
  ('Elena Marchetti', 'Museums over malls', 0.78, 'arts', 33020, false),
  ('Sami Haddad', 'Fast fingers', 0.58, 'technology', 12600, false),
  ('Grace Okafor', 'Quiz night host', 0.72, 'history', 27800, false),
  ('Lukas Brandt', 'I guess a lot', 0.45, 'sports', 7900, false),
  ('Hana Mori', 'Quietly competitive', 0.74, 'technology', 24500, false),
  ('Diego Farrow', 'New here', 0.40, 'science', 3100, false),
];

/// `opponent, category, hours ago, started by me, my result`.
/// A result of null means it is the player's turn.
const _duels = [
  (0, 'geography', 5, false, null),
  (3, 'sports', 40, false, null),
  (1, 'history', 26, true, 900),
  (2, 'arts', 50, true, 520),
  (5, 'geography', 74, false, 1010),
  (0, 'science', 98, true, 610),
  (4, '', 122, true, 990),
  (1, 'technology', 147, false, 1040),
  (2, '', 190, true, 760),
];

Json _duel(int index) {
  final (rival, category, hours, startedByMe, mine) = _duels[index];
  final pool =
      _questions
          .where((q) => category.isEmpty || q.category.name == category)
          .toList()
        ..shuffle(Random(index + 40));
  final questions = pool.take(Duel.length).toList();
  return {
    'id': 'duel$index',
    'opponentId': 'p$rival',
    'category': category.isEmpty ? null : category,
    'questionIds': [for (final q in questions) q.id],
    'createdAt': _ago(hours: hours),
    'repliesAt': _ago(hours: hours - 1),
    'startedByMe': startedByMe,
    'theirPoints': simulateOpponent(
      questions,
      skill: _rivals[rival].$3,
      seed: index + 1,
    ),
    'myPoints': mine == null
        ? <int>[]
        : [mine ~/ 5 + 20, 0, mine ~/ 5 + 40, mine ~/ 5, mine ~/ 5 - 60],
  };
}

final MockSeed mockSeed = {
  'questions': _bank,
  'quizzes': [
    for (final (i, quiz) in quizContent.indexed)
      {
        'id': 'quiz$i',
        'title': quiz.$1,
        'category': quiz.$2,
        'author': quiz.$3,
        'description': quiz.$4,
        'createdAt': _ago(days: 4 + i * 9),
        'questions': [
          for (final (j, line) in quiz.$5.trim().split('\n').indexed)
            questionJson('quiz$i-$j', quiz.$2, line, i + j),
        ],
      },
  ],
  'games': [for (var i = 0; i < _games.length; i++) _game(i)],
  'duels': [for (var i = 0; i < _duels.length; i++) _duel(i)],
  'rivals': [
    for (final (i, r) in _rivals.indexed)
      {
        'id': 'p$i',
        'name': r.$1,
        'motto': r.$2,
        'skill': r.$3,
        'favourite': r.$4,
        'earlierPoints': r.$5,
        'weekPoints': [
          for (var d = 0; d < 7; d++)
            (r.$3 * (900 + (i * 137 + d * 211) % 1500)).round(),
        ],
        'isFriend': r.$6,
      },
  ],
  'players': [
    {
      'id': 'me',
      'coins': 185,
      'lifelines': {'fiftyFifty': 3, 'extraTime': 2, 'skip': 1},
      'savedIds': ['geography-14', 'technology-12', 'arts-13', 'science-13'],
      'claimed': [
        'brain:1',
        'brain:2',
        'flawless:1',
        'survivor:1',
        'duellist:1',
        'author:1',
      ],
      'readNotices': [for (var i = 3; i < 9; i++) 'result:duel$i'],
    },
  ],
};
