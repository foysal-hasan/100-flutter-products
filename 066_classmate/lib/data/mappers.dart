import 'package:classmate/core/core.dart';

import '../domain/assignment.dart';
import '../domain/course.dart';
import '../domain/exam.dart';

RestRepository<Course> courseRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/courses',
  fromJson: (json) => Course(
    id: json['id'] as String,
    termId: json['termId'] as String,
    name: json['name'] as String,
    code: json['code'] as String? ?? '',
    teacher: json['teacher'] as String,
    room: json['room'] as String,
    color: json['color'] as int,
    credits: json['credits'] as int,
    target: json['target'] as int? ?? 85,
    meetings: [
      for (final m in (json['meetings'] as List<dynamic>).cast<Json>())
        Meeting(
          weekday: m['weekday'] as int,
          startMinute: m['startMinute'] as int,
          duration: m['duration'] as int,
          room: m['room'] as String? ?? '',
        ),
    ],
    weights: [
      for (final w in (json['weights'] as List<dynamic>).cast<Json>())
        GradeWeight(w['name'] as String, w['percent'] as int),
    ],
  ),
  toJson: (c) => {
    'id': c.id,
    'termId': c.termId,
    'name': c.name,
    'code': c.code,
    'teacher': c.teacher,
    'room': c.room,
    'color': c.color,
    'credits': c.credits,
    'target': c.target,
    'meetings': [
      for (final m in c.meetings)
        {
          'weekday': m.weekday,
          'startMinute': m.startMinute,
          'duration': m.duration,
          'room': m.room,
        },
    ],
    'weights': [
      for (final w in c.weights) {'name': w.name, 'percent': w.percent},
    ],
  },
);

RestRepository<Assignment> assignmentRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/assignments',
      fromJson: (json) => Assignment(
        id: json['id'] as String,
        title: json['title'] as String,
        courseId: json['courseId'] as String,
        due: DateTime.parse(json['due'] as String),
        notes: json['notes'] as String? ?? '',
        priority: Priority.values.byName(json['priority'] as String),
        isDone: json['isDone'] as bool? ?? false,
        steps: topicsFromJson(json['steps']),
        repeatWeeks: json['repeatWeeks'] as int? ?? 0,
      ),
      toJson: (a) => {
        'id': a.id,
        'title': a.title,
        'courseId': a.courseId,
        'due': a.due.toIso8601String(),
        'notes': a.notes,
        'priority': a.priority.name,
        'isDone': a.isDone,
        'steps': topicsToJson(a.steps),
        'repeatWeeks': a.repeatWeeks,
      },
    );

List<Topic> topicsFromJson(Object? json) => [
  for (final t in (json as List<dynamic>? ?? const []).cast<Json>())
    Topic(t['title'] as String, isDone: t['isDone'] as bool? ?? false),
];

List<Json> topicsToJson(List<Topic> topics) => [
  for (final t in topics) {'title': t.title, 'isDone': t.isDone},
];
