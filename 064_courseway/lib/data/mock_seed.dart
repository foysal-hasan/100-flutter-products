import 'package:courseway/core/core.dart';

import 'content/course_list.dart';
import 'course_text.dart';
import 'seed_community.dart';
import 'seed_notes.dart';
import 'seed_reviews.dart';

DateTime _day(int daysAgo, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
}

String iso(int daysAgo, [int hour = 0, int minute = 0]) =>
    _day(daysAgo, hour, minute).toUtc().toIso8601String();

Json _course(int index) {
  final meta = courseContent[index];
  final id = 'c$index';
  final parsed = parseCourse(id, meta.text);
  return {
    'id': id,
    'title': meta.title,
    'teacherId': 't${meta.teacher}',
    'category': meta.category,
    'level': meta.level,
    'color': meta.color,
    'about': meta.about,
    'outcomes': meta.outcomes.split('|'),
    'lessons': parsed.lessons,
    'quiz': parsed.quiz,
    'project': {
      'title': meta.project,
      'brief': meta.brief,
      'rubric': meta.rubric.split('|'),
    },
    'learners': meta.learners,
    'updatedAt': iso(meta.updated),
  };
}

/// Lessons finished by the demo learner: course, lesson, days ago.
const _finished = [
  (3, 1, 34),
  (3, 2, 32),
  (3, 3, 29),
  (0, 1, 22),
  (0, 2, 20),
  (0, 3, 17),
  (0, 4, 15),
  (7, 1, 14),
  (7, 2, 13),
  (7, 3, 10),
  (7, 4, 8),
  (5, 1, 7),
  (5, 2, 6),
  (2, 1, 5),
  (5, 3, 3),
  (1, 1, 2),
  (1, 2, 1),
];

const _projects = {
  0:
      'I painted a lemon on the windowsill. The first wash was pale yellow '
      'around a dry highlight. After it dried I glazed a thin violet on the '
      'shaded side, then dropped a soft shadow onto damp paper. Next time I '
      'would wait longer before the second glaze.',
  3:
      'I set the bin collection notice again with one family in two weights. '
      'The day is the largest element, the street names follow in regular, '
      'and the phone number moved to the bottom. Lines are short because '
      'people read it from two metres away.',
  5:
      'My talk was about sharpening kitchen knives. The opening promised '
      'one safe way to do it at home.',
  7:
      'I am preparing the talk about our studio rent. My alternative is a '
      'shared space nearby that costs a little less. The landlord wants a '
      'reliable tenant and few repairs. I can trade a longer contract, an '
      'earlier payment date and painting the hallway ourselves.',
};

Json _enrolment(
  int course, {
  required int since,
  bool submitted = false,
  int checked = 0,
  List<(int, double)> attempts = const [],
  int? certified,
  bool focus = false,
}) => {
  'id': 'c$course',
  'enrolledAt': iso(since, 9),
  'completed': {
    for (final (c, lesson, ago) in _finished)
      if (c == course) 'c$course-$lesson': iso(ago, 18, 20),
  },
  'attempts': [
    for (final (ago, score) in attempts) {'at': iso(ago, 19), 'score': score},
  ],
  'project': {
    'text': _projects[course] ?? '',
    'checked': [for (var i = 0; i < checked; i++) i],
    'submittedAt': submitted ? iso((certified ?? 0) + 1, 17) : null,
  },
  'certifiedAt': certified == null ? null : iso(certified, 19),
  'isFocus': focus,
};

final List<Json> _courseJson = [
  for (var i = 0; i < courseContent.length; i++) _course(i),
];

final MockSeed mockSeed = {
  'courses': _courseJson,
  'teachers': [
    for (final (i, t) in teacherContent.indexed)
      {'id': 't$i', 'name': t.$1, 'role': t.$2, 'bio': t.$3},
  ],
  'paths': const [
    {
      'id': 'path0',
      'title': 'From data to decisions',
      'description':
          'Write small programs, query tables and turn the results into a '
          'plan for the business.',
      'color': 0xFF1D4ED8,
      'courseIds': ['c1', 'c2', 'c6'],
    },
    {
      'id': 'path1',
      'title': 'A trained eye',
      'description':
          'Light, colour and letters: three crafts that sharpen how you look '
          'at things.',
      'color': 0xFFBE185D,
      'courseIds': ['c0', 'c4', 'c3'],
    },
    {
      'id': 'path2',
      'title': 'Speak and agree',
      'description': 'Present an idea calmly, then negotiate what comes next.',
      'color': 0xFFB45309,
      'courseIds': ['c5', 'c7'],
    },
  ],
  'enrolments': [
    _enrolment(1, since: 3, focus: true),
    _enrolment(2, since: 6),
    _enrolment(5, since: 8, checked: 1),
    _enrolment(7, since: 15, submitted: true, checked: 3, attempts: [(1, 0.5)]),
    _enrolment(
      0,
      since: 24,
      submitted: true,
      checked: 3,
      attempts: [(13, 0.5), (12, 1)],
      certified: 12,
    ),
    _enrolment(
      3,
      since: 36,
      submitted: true,
      checked: 3,
      attempts: [(26, 0.75)],
      certified: 26,
    ),
  ],
  'studylog': [
    for (final (i, (course, lesson, ago)) in _finished.reversed.indexed)
      {
        'id': 'log$i',
        'courseId': 'c$course',
        'lessonId': 'c$course-$lesson',
        'at': iso(ago, 18, 20),
        'minutes':
            ((_courseJson[course]['lessons'] as List<Json>)[lesson -
                    1]['minutes']
                as int),
      },
  ],
  'notes': seedNotes(),
  'threads': seedThreads(),
  'reviews': seedReviews(),
  'profiles': [
    {
      'id': 'me',
      'saved': ['c4', 'c6'],
      'following': ['t1', 't0'],
      'readNotices': ['certificate:c3', 'certificate:c0'],
    },
  ],
};
