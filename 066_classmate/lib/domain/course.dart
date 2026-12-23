import 'package:classmate/core/core.dart';

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// One weekly time slot of a course.
class Meeting extends Equatable {
  const Meeting({
    required this.weekday,
    required this.startMinute,
    required this.duration,
    this.room = '',
  });

  /// ISO weekday, Monday is 1.
  final int weekday;

  /// Minutes after midnight.
  final int startMinute;
  final int duration;

  /// Overrides [Course.room] when not empty, for example for a lab.
  final String room;

  int get endMinute => startMinute + duration;

  bool overlaps(Meeting other) =>
      weekday == other.weekday &&
      startMinute < other.endMinute &&
      other.startMinute < endMinute;

  @override
  List<Object?> get props => [weekday, startMinute, duration, room];
}

/// A graded component of a course and its share of the final mark.
class GradeWeight extends Equatable {
  const GradeWeight(this.name, this.percent);

  final String name;
  final int percent;

  @override
  List<Object?> get props => [name, percent];
}

class Course extends Entity {
  const Course({
    required this.id,
    required this.termId,
    required this.name,
    required this.code,
    required this.teacher,
    required this.room,
    required this.color,
    required this.credits,
    required this.meetings,
    required this.weights,
    this.target = 85,
  });

  @override
  final String id;
  final String termId;
  final String name;
  final String code;
  final String teacher;
  final String room;
  final int color;
  final int credits;
  final List<Meeting> meetings;

  /// Grade components; percentages add up to 100.
  final List<GradeWeight> weights;

  /// Percentage the student aims for.
  final int target;

  Course copyWith({int? target}) => Course(
    id: id,
    termId: termId,
    name: name,
    code: code,
    teacher: teacher,
    room: room,
    color: color,
    credits: credits,
    meetings: meetings,
    weights: weights,
    target: target ?? this.target,
  );

  @override
  List<Object?> get props => [
    id,
    termId,
    name,
    code,
    teacher,
    room,
    color,
    credits,
    meetings,
    weights,
    target,
  ];
}

/// A meeting on a concrete date.
class Lesson extends Equatable {
  const Lesson(this.course, this.meeting, this.date);

  final Course course;
  final Meeting meeting;
  final DateTime date;

  String get room => meeting.room.isEmpty ? course.room : meeting.room;
  DateTime get start =>
      DateTime(date.year, date.month, date.day, 0, meeting.startMinute);
  DateTime get end =>
      DateTime(date.year, date.month, date.day, 0, meeting.endMinute);

  bool isLive(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  /// Identifies this lesson in attendance records.
  String get key =>
      '${course.id}_${Fmt.pattern('yyyyMMdd', date)}_${meeting.startMinute}';

  @override
  List<Object?> get props => [course, meeting, date];
}

/// Formats minutes after midnight as `09:30`.
String clockLabel(int minute) =>
    '${(minute ~/ 60 % 24).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

/// First course sharing a time slot with [candidate]. Back-to-back lessons are
/// allowed.
Course? findClash(Iterable<Course> courses, Course candidate) {
  for (final c in courses) {
    if (c.id == candidate.id || c.termId != candidate.termId) continue;
    for (final a in c.meetings) {
      if (candidate.meetings.any(a.overlaps)) return c;
    }
  }
  return null;
}

/// True when two meetings of the same list overlap.
bool hasSelfClash(List<Meeting> meetings) {
  for (var i = 0; i < meetings.length; i++) {
    for (var j = i + 1; j < meetings.length; j++) {
      if (meetings[i].overlaps(meetings[j])) return true;
    }
  }
  return false;
}
