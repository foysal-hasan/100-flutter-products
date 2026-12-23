import 'package:classmate/core/core.dart';

/// Midnight [offset] days from today, plus [minute].
String day(int offset, [int minute = 0]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + offset,
    0,
    minute,
  ).toIso8601String();
}

const currentTerm = 'term3';

Json _course(
  String id,
  String name,
  String code,
  String teacher,
  String room,
  int color,
  int credits,
  List<(int, int, int)> meetings,
  Map<String, int> weights, {
  int target = 88,
  String termId = currentTerm,
  String labRoom = '',
}) => {
  'id': id,
  'termId': termId,
  'name': name,
  'code': code,
  'teacher': teacher,
  'room': room,
  'color': color,
  'credits': credits,
  'target': target,
  'meetings': [
    for (final (i, m) in meetings.indexed)
      {
        'weekday': m.$1,
        'startMinute': m.$2,
        'duration': m.$3,
        'room': i == meetings.length - 1 ? labRoom : '',
      },
  ],
  'weights': [
    for (final w in weights.entries) {'name': w.key, 'percent': w.value},
  ],
};

final seedTerms = <Json>[
  {
    'id': 'term1',
    'name': 'Year 1, Autumn',
    'start': day(-430),
    'end': day(-300),
    'recordedGpa': 3.21,
    'recordedCredits': 18,
  },
  {
    'id': 'term2',
    'name': 'Year 1, Spring',
    'start': day(-270),
    'end': day(-130),
    'recordedGpa': 3.54,
    'recordedCredits': 20,
  },
  {
    'id': currentTerm,
    'name': 'Year 2, Term 1',
    'start': day(-58),
    'end': day(54),
  },
  {'id': 'term4', 'name': 'Year 2, Term 2', 'start': day(75), 'end': day(190)},
];

final seedBreaks = <Json>[
  {'id': 'reading', 'name': 'Reading week', 'start': day(-35), 'end': day(-31)},
  {'id': 'midterm', 'name': 'Mid-term break', 'start': day(17), 'end': day(24)},
];

final seedCourses = <Json>[
  _course(
    'calc',
    'Calculus II',
    'MATH 202',
    'Dr. Imani Okoro',
    'Hall B204',
    0xFF2563EB,
    4,
    [(1, 540, 60), (3, 540, 60), (5, 540, 60)],
    {'Homework': 20, 'Quizzes': 20, 'Midterm': 25, 'Final exam': 35},
    target: 92,
  ),
  _course(
    'phys',
    'Physics: Mechanics',
    'PHYS 110',
    'Prof. Lars Lindqvist',
    'Hall A101',
    0xFF7C3AED,
    4,
    [(2, 570, 75), (4, 570, 75), (5, 840, 120)],
    {'Lab reports': 30, 'Midterm': 30, 'Final exam': 40},
    target: 88,
    labRoom: 'Lab 3',
  ),
  _course(
    'lit',
    'World Literature',
    'LIT 140',
    'Ms. Clara Duval',
    'Room 112',
    0xFFDB2777,
    3,
    [(1, 630, 75), (3, 630, 75)],
    {'Essays': 50, 'Participation': 15, 'Final paper': 35},
    target: 93,
  ),
  _course(
    'cs',
    'Data Structures',
    'CS 210',
    'Dr. Ravi Menon',
    'Room 301',
    0xFF059669,
    4,
    [(1, 780, 60), (2, 780, 60), (4, 780, 90)],
    {'Projects': 40, 'Quizzes': 20, 'Final exam': 40},
    target: 90,
    labRoom: 'CS Studio 1',
  ),
  _course(
    'hist',
    'Modern History',
    'HIST 121',
    'Mr. Owen Hart',
    'Room 208',
    0xFFD97706,
    3,
    [(3, 840, 75), (5, 660, 75)],
    {'Source notes': 30, 'Presentation': 25, 'Final exam': 45},
    target: 85,
  ),
  _course(
    'span',
    'Spanish B1',
    'SPAN 201',
    'Sra. Lucia Vega',
    'Room 015',
    0xFFDC2626,
    2,
    [(2, 960, 60), (4, 960, 60)],
    {'Vocabulary': 30, 'Oral': 30, 'Final exam': 40},
    target: 83,
  ),
];
