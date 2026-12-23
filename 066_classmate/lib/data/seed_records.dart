import 'package:classmate/core/core.dart';

import 'seed_courses.dart';

Json _grade(
  String courseId,
  String category,
  String title,
  num score,
  num outOf,
  int inDays,
) => {
  'id': '${courseId}_${title.toLowerCase().replaceAll(' ', '_')}',
  'courseId': courseId,
  'category': category,
  'title': title,
  'score': score,
  'outOf': outOf,
  'date': day(inDays),
};

final seedGrades = <Json>[
  _grade('calc', 'Homework', 'Problem set 1', 18, 20, -49),
  _grade('calc', 'Quizzes', 'Limits quiz', 8, 10, -42),
  _grade('calc', 'Homework', 'Problem set 2', 19, 20, -28),
  _grade('calc', 'Quizzes', 'Integrals quiz', 9.5, 10, -20),
  _grade('calc', 'Midterm', 'Midterm', 46, 50, -9),
  _grade('calc', 'Homework', 'Problem set 3', 20, 20, -3),
  _grade('phys', 'Lab reports', 'Free fall lab', 41, 50, -44),
  _grade('phys', 'Lab reports', 'Projectile lab', 43, 50, -27),
  _grade('phys', 'Lab reports', 'Friction lab', 45, 50, -5),
  _grade('lit', 'Essays', 'Close reading essay', 91, 100, -38),
  _grade('lit', 'Participation', 'Seminar month 1', 10, 10, -29),
  _grade('lit', 'Essays', 'Comparative essay', 95, 100, -11),
  _grade('cs', 'Projects', 'Linked list project', 88, 100, -40),
  _grade('cs', 'Quizzes', 'Complexity quiz', 17, 20, -26),
  _grade('cs', 'Quizzes', 'Stacks quiz', 19, 20, -16),
  _grade('cs', 'Projects', 'Hash map project', 93, 100, -2),
  _grade('span', 'Vocabulary', 'Vocabulary 1 to 6', 71, 90, -25),
  _grade('span', 'Oral', 'Oral presentation', 24, 30, -4),
  _grade('span', 'Vocabulary', 'Vocabulary 7 to 11', 62, 75, -8),
];

/// Marks for every lesson of the past eight weeks. Lessons listed in the
/// pattern of a course are missed, late or excused.
List<Json> seedAttendance() {
  const special = {
    'calc': {5: 'late', 13: 'absent'},
    'phys': {4: 'absent', 9: 'excused', 12: 'late'},
    'lit': {6: 'late'},
    'cs': {7: 'absent', 14: 'absent'},
    'hist': {3: 'absent'},
    'span': {1: 'absent', 4: 'absent', 7: 'late', 9: 'absent', 12: 'absent'},
  };
  final today = DateTime.now();
  final marks = <Json>[];
  for (final course in seedCourses) {
    var lesson = 0;
    for (var back = 1; back <= 56; back++) {
      if (back >= 31 && back <= 35) continue;
      final date = DateTime(today.year, today.month, today.day - back);
      for (final m in (course['meetings'] as List<dynamic>).cast<Json>()) {
        if (m['weekday'] != date.weekday) continue;
        final minute = m['startMinute'] as int;
        lesson++;
        marks.add({
          'id':
              '${course['id']}_${Fmt.pattern('yyyyMMdd', date)}_${m['startMinute']}',
          'courseId': course['id'],
          'start': DateTime(
            date.year,
            date.month,
            date.day,
            0,
            minute,
          ).toIso8601String(),
          'presence': special[course['id']]?[lesson] ?? 'present',
        });
      }
    }
  }
  return marks;
}

List<Json> seedSessions() {
  const done = <(String, String, int, int, int)>[
    ('calc', 'Integration by parts', 0, 420, 50),
    ('phys', 'Work and energy problems', -1, 1080, 75),
    ('cs', 'Tree rotations', -1, 1200, 45),
    ('lit', 'Reading: magical realism', -2, 1140, 60),
    ('calc', 'Problem set 3', -3, 1080, 90),
    ('span', 'Vocabulary review', -4, 1050, 25),
    ('cs', 'Hash map project', -4, 1110, 110),
    ('phys', 'Friction lab write-up', -5, 1080, 80),
    ('hist', 'Chapter 6 notes', -6, 1020, 40),
    ('calc', 'Series introduction', -8, 1080, 50),
    ('lit', 'Comparative essay', -9, 1110, 95),
    ('cs', 'Quiz preparation', -10, 1140, 60),
    ('calc', 'Midterm revision', -12, 1020, 120),
    ('calc', 'Midterm revision', -14, 1080, 100),
    ('phys', 'Momentum reading', -15, 1080, 45),
    ('span', 'Monologue practice', -16, 1050, 30),
    ('hist', 'Treaties source notes', -17, 1080, 70),
    ('cs', 'Stacks and queues', -18, 1140, 55),
  ];
  return [
    for (final (i, s) in done.indexed)
      {
        'id': 's$i',
        'courseId': s.$1,
        'title': s.$2,
        'start': day(s.$3, s.$4),
        'minutes': s.$5,
        'examId': null,
        'isDone': true,
      },
    {
      'id': 'p1',
      'courseId': 'phys',
      'title': 'Work and energy',
      'start': day(0, 1140),
      'minutes': 45,
      'examId': 'e1',
      'isDone': false,
    },
    {
      'id': 'p2',
      'courseId': 'cs',
      'title': 'Load factor',
      'start': day(1, 1080),
      'minutes': 30,
      'examId': 'e2',
      'isDone': false,
    },
  ];
}
