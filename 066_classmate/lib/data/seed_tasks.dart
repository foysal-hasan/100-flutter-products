import 'package:classmate/core/core.dart';

import 'seed_courses.dart';

Json _task(
  String id,
  String title,
  String courseId,
  int inDays,
  String priority, {
  bool done = false,
  String notes = '',
  int repeat = 0,
  List<String> steps = const [],
  int stepsDone = 0,
}) => {
  'id': id,
  'title': title,
  'courseId': courseId,
  'due': day(inDays),
  'priority': priority,
  'isDone': done,
  'notes': notes,
  'repeatWeeks': repeat,
  'steps': [
    for (final (i, s) in steps.indexed)
      {'title': s, 'isDone': done || i < stepsDone},
  ],
};

final seedAssignments = <Json>[
  _task(
    '1',
    'Integration by parts worksheet',
    'calc',
    0,
    'high',
    notes: 'Problems 4 to 18. Show every step, including the choice of u.',
    repeat: 1,
    steps: ['Problems 4 to 9', 'Problems 10 to 14', 'Problems 15 to 18'],
    stepsDone: 2,
  ),
  _task(
    '2',
    'Pendulum lab report',
    'phys',
    2,
    'high',
    notes: 'Include the error analysis table and the residual plot.',
    steps: [
      'Clean the timing data',
      'Plot period against length',
      'Error analysis',
      'Write the discussion',
    ],
    stepsDone: 2,
  ),
  _task(
    '3',
    'Essay outline: magical realism',
    'lit',
    1,
    'medium',
    notes: 'One page, three sources, one counter-argument.',
    steps: ['Choose three sources', 'Draft the thesis', 'Outline paragraphs'],
    stepsDone: 1,
  ),
  _task(
    '4',
    'Implement a balanced tree',
    'cs',
    5,
    'medium',
    notes: 'Insert, delete and in-order traversal. Unit tests count for 20%.',
    steps: ['Rotations', 'Insert', 'Delete', 'Unit tests'],
    stepsDone: 1,
  ),
  _task('5', 'Read chapters 7 and 8', 'hist', -1, 'medium'),
  _task('6', 'Vocabulary set 12', 'span', 1, 'low', repeat: 1),
  _task('7', 'Series convergence practice', 'calc', 6, 'medium'),
  _task(
    '8',
    'Source comparison notes',
    'hist',
    11,
    'low',
    notes: 'Compare two newspapers reporting the same event.',
  ),
  _task('9', 'Collision simulation write-up', 'phys', 9, 'medium'),
  _task(
    '10',
    'Final paper proposal',
    'lit',
    13,
    'high',
    steps: ['Pick a novel', 'Meet Ms. Duval', 'Write 300 words'],
  ),
  _task('11', 'Peer review two outlines', 'lit', 4, 'low'),
  _task('12', 'Graph traversal exercises', 'cs', 12, 'low'),
  _task('13', 'Record a two-minute monologue', 'span', 8, 'medium'),
  _task('14', 'Hash map benchmarks', 'cs', -4, 'medium', done: true),
  _task('15', 'Oral presentation recording', 'span', -6, 'high', done: true),
  _task('16', 'Substitution worksheet', 'calc', -7, 'high', done: true),
  _task('17', 'Friction lab report', 'phys', -9, 'high', done: true),
  _task('18', 'Source notes: treaties', 'hist', -10, 'medium', done: true),
  _task('19', 'Response to chapter 5', 'lit', -12, 'low', done: true),
];

/// Exams never fall on a weekend; those move to the following Monday.
String _weekday(int inDays, int minute) {
  final now = DateTime.now();
  final weekday = DateTime(now.year, now.month, now.day + inDays).weekday;
  return day(inDays + (weekday > 5 ? 8 - weekday : 0), minute);
}

Json _exam(
  String id,
  String courseId,
  String title,
  int inDays,
  int minute,
  int duration,
  String room,
  String seat,
  Map<String, bool> topics,
) => {
  'id': id,
  'courseId': courseId,
  'title': title,
  'start': _weekday(inDays, minute),
  'duration': duration,
  'room': room,
  'seat': seat,
  'topics': [
    for (final t in topics.entries) {'title': t.key, 'isDone': t.value},
  ],
};

final seedExams = <Json>[
  _exam('e1', 'phys', 'Mechanics midterm', 6, 600, 90, 'Main Hall', 'C14', {
    'Kinematics in two dimensions': true,
    "Newton's laws": true,
    'Work and energy': false,
    'Momentum and collisions': false,
    'Rotational motion': false,
  }),
  _exam('e2', 'cs', 'Trees and hashing quiz', 3, 780, 45, 'Room 301', '', {
    'Binary search trees': true,
    'Rotations': true,
    'Hash collisions': true,
    'Load factor': false,
  }),
  _exam('e3', 'span', 'Oral exam', 14, 930, 20, 'Room 015', '', {
    'Past tenses': false,
    'Giving opinions': false,
    'Travel vocabulary': true,
  }),
  _exam('e4', 'calc', 'Final exam', 45, 540, 180, 'Main Hall', 'F07', {
    'Integration techniques': false,
    'Improper integrals': false,
    'Sequences and series': false,
    'Power series': false,
    'Parametric curves': false,
  }),
  _exam('e5', 'hist', 'Final exam', 48, 600, 120, 'Main Hall', 'B22', {
    'The interwar years': false,
    'Decolonisation': false,
    'The Cold War': false,
  }),
  _exam('e6', 'calc', 'Midterm', -13, 540, 90, 'Main Hall', 'A09', {
    'Substitution': true,
    'Integration by parts': true,
    'Areas and volumes': true,
  }),
];
