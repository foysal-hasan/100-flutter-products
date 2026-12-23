import 'dart:math';

import 'package:mathsprint/core/core.dart';

import '../domain/daily.dart';
import '../domain/run.dart';
import '../domain/skill.dart';
import 'mappers.dart';
import 'tricks_content.dart';

DateTime _day(int daysAgo, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
}

/// `player, days ago, hour, kind, skill, level, answers, mistakes, seconds
/// per answer`.
const _runs = [
  ('alex', 1, 19, 'daily', null, 1, 20, 2, 4.1),
  ('alex', 1, 8, 'sprint', 'multiplication', 3, 13, 1, 4.6),
  ('alex', 2, 20, 'daily', null, 1, 20, 1, 4.3),
  ('alex', 2, 18, 'sprint', 'addition', 4, 14, 2, 4.2),
  ('alex', 3, 19, 'daily', null, 1, 20, 3, 4.6),
  ('alex', 3, 7, 'marathon', 'multiplication', 3, 20, 2, 3.9),
  ('alex', 4, 21, 'sprint', 'division', 3, 13, 3, 4.6),
  ('alex', 4, 20, 'daily', null, 1, 20, 2, 4.7),
  ('alex', 5, 8, 'survival', 'multiplication', 3, 23, 1, 3.4),
  ('alex', 6, 19, 'sprint', 'percent', 2, 12, 2, 4.9),
  ('alex', 8, 18, 'sprint', 'multiplication', 3, 15, 3, 4.0),
  ('alex', 9, 19, 'daily', null, 1, 20, 4, 5.0),
  ('alex', 9, 18, 'sprint', 'subtraction', 3, 13, 1, 4.7),
  ('alex', 11, 7, 'sprint', 'division', 2, 17, 1, 3.5),
  ('alex', 12, 20, 'marathon', 'addition', 3, 20, 1, 3.2),
  ('alex', 13, 19, 'sprint', 'squares', 2, 15, 2, 3.9),
  ('alex', 15, 19, 'sprint', 'multiplication', 2, 18, 1, 3.3),
  ('alex', 16, 8, 'sprint', 'order', 2, 10, 2, 5.8),
  ('alex', 18, 19, 'sprint', 'division', 2, 13, 3, 4.5),
  ('alex', 19, 20, 'sprint', 'subtraction', 2, 19, 0, 3.1),
  ('alex', 21, 19, 'sprint', 'addition', 3, 17, 1, 3.5),
  ('alex', 24, 18, 'sprint', 'multiplication', 2, 14, 3, 4.2),
  ('mia', 1, 16, 'sprint', 'multiplication', 1, 14, 2, 4.2),
  ('mia', 2, 16, 'sprint', 'addition', 2, 14, 1, 4.3),
  ('mia', 4, 17, 'practice', 'multiplication', 1, 10, 3, 6.1),
  ('mia', 5, 16, 'sprint', 'subtraction', 2, 12, 2, 4.9),
  ('mia', 7, 16, 'sprint', 'multiplication', 1, 11, 4, 5.2),
  ('mia', 9, 17, 'sprint', 'addition', 1, 19, 0, 3.0),
  ('noah', 1, 17, 'sprint', 'addition', 1, 12, 1, 4.8),
  ('noah', 3, 17, 'sprint', 'subtraction', 1, 9, 2, 6.2),
  ('noah', 6, 17, 'sprint', 'addition', 1, 10, 2, 5.7),
];

Json _run(int index) {
  final (player, days, hour, kind, skillName, level, count, wrong, pace) =
      _runs[index];
  final random = Random(index * 31 + 5);
  final factory = ProblemFactory(random);
  final skill = skillName == null ? null : Skill.values.byName(skillName);
  final problems = kind == 'daily'
      ? dailySet(_day(days))
      : [for (var i = 0; i < count; i++) factory.next(skill!, level)];
  // One strike ends on its only mistake.
  final misses = kind == 'survival'
      ? {count - 1}
      : {for (var i = 0; i < wrong; i++) (i * 6 + 3 + index) % count};
  final answers = [
    for (final (i, problem) in problems.indexed)
      Answer(
        problem: problem,
        given: misses.contains(i)
            ? problem.answer + (problem.answer > 10 ? 10 : 1)
            : problem.answer,
        ms: (pace * (650 + random.nextInt(700))).round(),
      ),
  ];
  final total = answers.fold(0, (sum, a) => sum + a.ms);
  return runToJson(
    Run(
      id: 'run$index',
      playerId: player,
      kind: RunKind.values.byName(kind),
      title: skill?.label ?? 'Daily set',
      skill: skill,
      level: level,
      at: _day(days, hour, index),
      ms: kind == 'sprint' ? 60000 : total,
      limitSeconds: kind == 'sprint' ? 60 : 0,
      answers: answers,
    ),
  );
}

Json _player(
  String id,
  String name,
  String icon,
  int color,
  Map<String, int> levels,
  int goal,
) => {
  'id': id,
  'name': name,
  'icon': icon,
  'color': color,
  'createdAt': _day(30).toUtc().toIso8601String(),
  'levels': levels,
  'weeklyGoal': goal,
};

Json _trick(int index) {
  final [head, ...lines] = trickContent[index].trim().split('\n');
  final [title, skill, drill, summary, why] = head.split('|');
  return {
    'id': 'trick$index',
    'title': title,
    'skill': skill,
    'drill': drill,
    'summary': summary,
    'why': why,
    'examples': [
      for (final line in lines)
        () {
          final parts = line.split('|');
          return {
            'problem': parts.first,
            'steps': parts.sublist(1, parts.length - 1),
            'answer': parts.last,
          };
        }(),
    ],
  };
}

final MockSeed mockSeed = {
  'players': [
    _player('alex', 'Alex', 'rocket', 0xFFEF4444, {
      'addition': 4,
      'subtraction': 3,
      'multiplication': 3,
      'division': 3,
      'squares': 2,
      'percent': 2,
      'order': 2,
    }, 10),
    _player('mia', 'Mia', 'cat', 0xFF2563EB, {
      'addition': 2,
      'subtraction': 2,
    }, 5),
    _player('noah', 'Noah', 'ball', 0xFF0D9488, <String, int>{}, 3),
  ],
  'runs': [for (var i = 0; i < _runs.length; i++) _run(i)],
  'presets': const [
    {
      'id': 'preset0',
      'name': 'Morning warm-up',
      'skills': ['addition', 'subtraction'],
      'level': 2,
      'seconds': 60,
      'count': 0,
    },
    {
      'id': 'preset1',
      'name': 'Shopping maths',
      'skills': ['percent', 'addition'],
      'level': 3,
      'seconds': 0,
      'count': 15,
    },
    {
      'id': 'preset2',
      'name': 'Mia: Friday test',
      'skills': ['multiplication', 'division'],
      'level': 1,
      'seconds': 0,
      'count': 20,
    },
  ],
  'duels': [
    for (final (i, d) in const [
      ('alex', 'mia', 10, 7, 3),
      ('mia', 'noah', 10, 4, 6),
      ('mia', 'alex', 10, 9, 10),
      ('alex', 'mia', 10, 5, 17),
    ].indexed)
      {
        'id': 'duel$i',
        'firstId': d.$1,
        'secondId': d.$2,
        'firstScore': d.$3,
        'secondScore': d.$4,
        'at': _day(d.$5, 18, 30).toUtc().toIso8601String(),
      },
  ],
  'tricks': [for (var i = 0; i < trickContent.length; i++) _trick(i)],
};
