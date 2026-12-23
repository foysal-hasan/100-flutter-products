import 'package:focusdial/core/core.dart';

const _tasks =
    <
      (
        String id,
        String title,
        String? project,
        int estimate,
        bool done,
        String notes,
      )
    >[
      (
        't1',
        'Write thesis introduction',
        'p1',
        12,
        false,
        'Open with the river study. End on the research question.',
      ),
      (
        't2',
        'Refactor payment module',
        'p2',
        14,
        false,
        'Split the gateway from the receipt logic.',
      ),
      ('t3', 'Practise piano scales', 'p3', 8, false, ''),
      (
        't4',
        'Prepare quarterly review',
        'p2',
        3,
        false,
        'Numbers are in the shared sheet.',
      ),
      (
        't5',
        'Study linear algebra',
        'p4',
        16,
        false,
        'Chapters 4 to 6, all odd exercises.',
      ),
      ('t6', 'Read two related papers', 'p1', 6, false, ''),
      ('t7', 'Fix flaky checkout test', 'p2', 2, false, ''),
      (
        't8',
        'Learn the slow movement',
        'p3',
        18,
        false,
        'Hands separately first.',
      ),
      ('t9', 'Sort tax documents', null, 2, false, ''),
      ('t10', 'Outline the methods chapter', 'p1', 12, true, ''),
      ('t11', 'Ship version 4.2', 'p2', 10, true, ''),
      ('t12', 'Eigenvalue problem set', 'p4', 12, true, ''),
      ('t13', 'Literature review', 'p1', 10, true, ''),
      ('t14', 'Migrate the image service', 'p2', 10, true, ''),
      ('t15', 'Nocturne, first half', 'p3', 9, true, ''),
      ('t16', 'Prepare the linear maps exam', 'p4', 8, true, ''),
      ('t17', 'Rebuild the invoice screen', 'p2', 12, true, ''),
    ];

/// Tasks worked on in the last nine days, and before.
const _recent = ['t1', 't2', 't5', 't3', 't1', 't6', 't8', 't2', 't5'];
const _earlier = ['t10', 't12', 't13', 't14', 't15', 't16', 't17', 't11'];

String _taskOn(int daysAgo, int index) => daysAgo <= 9
    ? _recent[(daysAgo * 4 + index ~/ 2) % _recent.length]
    : _earlier[(daysAgo * 3 + index ~/ 2) % _earlier.length];

const _notes = [
  'First draft of two paragraphs.',
  'Got stuck on the last step, continue there.',
  'Best round of the day.',
  'Kept checking messages.',
];

const _reasons = ['phone', 'thoughts', 'people', 'phone', 'noise'];

String _day(int offset, [int minutes = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + offset,
    0,
    minutes,
  ).toIso8601String();
}

/// Sessions of one past day: an early block, and an afternoon one on busy days.
List<Json> _pastDay(int daysAgo) {
  final now = DateTime.now();
  final weekday = DateTime(now.year, now.month, now.day - daysAgo).weekday;
  final count = weekday >= DateTime.saturday
      ? daysAgo % 3
      : const [5, 6, 7, 5, 8][daysAgo % 5];
  return [
    for (var i = 0; i < count; i++)
      {
        'id': 's$daysAgo-$i',
        'startedAt': _day(
          -daysAgo,
          (i < 4 ? 8 * 60 + 30 : 14 * 60) + (i % 4) * 32 + (daysAgo % 4) * 15,
        ),
        'minutes': (daysAgo + i) % 9 == 4 ? 14 : 25,
        'completed': (daysAgo + i) % 9 != 4,
        'taskId': _taskOn(daysAgo, i),
        'rating': (daysAgo + i) % 7 == 0 ? 0 : 3 + (daysAgo * 3 + i) % 3,
        'note': (daysAgo + i) % 6 == 0 ? _notes[i % _notes.length] : '',
        'distractions': [
          for (var d = 0; d < (daysAgo * 2 + i) % 4 - 1; d++)
            _reasons[(daysAgo + i + d) % _reasons.length],
        ],
      },
  ];
}

/// Two finished rounds today, as long as today is old enough for them.
List<Json> _today() {
  final now = DateTime.now();
  return [
    for (final (i, minutesAgo) in const [40, 75].indexed)
      if (now.subtract(Duration(minutes: minutesAgo)).isSameDay(now))
        {
          'id': 's0-$i',
          'startedAt': now
              .subtract(Duration(minutes: minutesAgo))
              .toIso8601String(),
          'minutes': 25,
          'taskId': 't1',
          'rating': 4,
          'distractions': i == 0 ? const <String>[] : const ['phone'],
        },
  ];
}

Json _block(int n, int day, int start, String task, int rounds, int length) => {
  'id': 'b$n',
  'day': _day(day),
  'start': start,
  'rounds': rounds,
  'length': length,
  'taskId': task,
  'presetId': 'classic',
};

final MockSeed mockSeed = {
  'presets': [
    {
      'id': 'classic',
      'name': 'Classic',
      'focus': 25,
      'shortBreak': 5,
      'longBreak': 15,
      'rounds': 4,
    },
    {
      'id': 'deep',
      'name': 'Deep work',
      'focus': 50,
      'shortBreak': 10,
      'longBreak': 30,
      'rounds': 2,
    },
    {
      'id': 'sprint',
      'name': 'Quick start',
      'focus': 10,
      'shortBreak': 2,
      'longBreak': 10,
      'rounds': 6,
    },
    {
      'id': 'flow',
      'name': 'Flow',
      'focus': 45,
      'shortBreak': 10,
      'longBreak': 20,
      'rounds': 4,
      'openEnded': true,
    },
  ],
  'projects': [
    {'id': 'p1', 'name': 'Thesis', 'color': 0xFFF97316, 'weeklyGoal': 300},
    {'id': 'p2', 'name': 'Client work', 'color': 0xFF3B82F6, 'weeklyGoal': 420},
    {'id': 'p3', 'name': 'Piano', 'color': 0xFFA855F7, 'weeklyGoal': 120},
    {'id': 'p4', 'name': 'Mathematics', 'color': 0xFF22C55E, 'weeklyGoal': 180},
  ],
  'tasks': [
    for (final (id, title, project, estimate, done, notes) in _tasks)
      {
        'id': id,
        'title': title,
        'projectId': project,
        'estimate': estimate,
        'done': done,
        'notes': notes,
      },
  ],
  'plan': [
    _block(1, 0, 9 * 60, 't1', 4, 115),
    _block(2, 0, 11 * 60 + 30, 't2', 2, 55),
    _block(3, 0, 14 * 60, 't5', 3, 85),
    _block(4, 0, 17 * 60, 't3', 1, 25),
    _block(5, -1, 16 * 60, 't9', 2, 55),
    _block(6, 1, 9 * 60, 't4', 3, 85),
    _block(7, 1, 13 * 60, 't6', 2, 55),
  ],
  'sessions': [
    ..._today(),
    for (var day = 1; day <= 34; day++) ..._pastDay(day),
  ],
};
