import 'package:classmate/core/core.dart';

import '../domain/attendance.dart';
import '../domain/exam.dart';
import '../domain/gradebook.dart';
import '../domain/study.dart';
import '../domain/term.dart';
import 'mappers.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

RestRepository<GradeItem> gradeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/grades',
  fromJson: (json) => GradeItem(
    id: json['id'] as String,
    courseId: json['courseId'] as String,
    category: json['category'] as String,
    title: json['title'] as String,
    score: (json['score'] as num).toDouble(),
    outOf: (json['outOf'] as num).toDouble(),
    date: _date(json['date']),
  ),
  toJson: (g) => {
    'id': g.id,
    'courseId': g.courseId,
    'category': g.category,
    'title': g.title,
    'score': g.score,
    'outOf': g.outOf,
    'date': g.date.toIso8601String(),
  },
);

RestRepository<AttendanceMark> attendanceRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/attendance',
      fromJson: (json) => AttendanceMark(
        id: json['id'] as String,
        courseId: json['courseId'] as String,
        start: _date(json['start']),
        presence: Presence.values.byName(json['presence'] as String),
      ),
      toJson: (m) => {
        'id': m.id,
        'courseId': m.courseId,
        'start': m.start.toIso8601String(),
        'presence': m.presence.name,
      },
    );

RestRepository<Exam> examRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/exams',
  fromJson: (json) => Exam(
    id: json['id'] as String,
    courseId: json['courseId'] as String,
    title: json['title'] as String,
    start: _date(json['start']),
    duration: json['duration'] as int,
    room: json['room'] as String,
    seat: json['seat'] as String? ?? '',
    topics: topicsFromJson(json['topics']),
  ),
  toJson: (e) => {
    'id': e.id,
    'courseId': e.courseId,
    'title': e.title,
    'start': e.start.toIso8601String(),
    'duration': e.duration,
    'room': e.room,
    'seat': e.seat,
    'topics': topicsToJson(e.topics),
  },
);

RestRepository<StudySession> sessionRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sessions',
  fromJson: (json) => StudySession(
    id: json['id'] as String,
    courseId: json['courseId'] as String,
    title: json['title'] as String,
    start: _date(json['start']),
    minutes: json['minutes'] as int,
    examId: json['examId'] as String?,
    isDone: json['isDone'] as bool? ?? false,
  ),
  toJson: (s) => {
    'id': s.id,
    'courseId': s.courseId,
    'title': s.title,
    'start': s.start.toIso8601String(),
    'minutes': s.minutes,
    'examId': s.examId,
    'isDone': s.isDone,
  },
);

RestRepository<Term> termRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/terms',
  fromJson: (json) => Term(
    id: json['id'] as String,
    name: json['name'] as String,
    start: _date(json['start']),
    end: _date(json['end']),
    recordedGpa: (json['recordedGpa'] as num?)?.toDouble(),
    recordedCredits: json['recordedCredits'] as int? ?? 0,
  ),
  toJson: (t) => {
    'id': t.id,
    'name': t.name,
    'start': t.start.toIso8601String(),
    'end': t.end.toIso8601String(),
    'recordedGpa': t.recordedGpa,
    'recordedCredits': t.recordedCredits,
  },
);

RestRepository<SchoolBreak> breakRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/breaks',
  fromJson: (json) => SchoolBreak(
    id: json['id'] as String,
    name: json['name'] as String,
    start: _date(json['start']),
    end: _date(json['end']),
  ),
  toJson: (b) => {
    'id': b.id,
    'name': b.name,
    'start': b.start.toIso8601String(),
    'end': b.end.toIso8601String(),
  },
);
