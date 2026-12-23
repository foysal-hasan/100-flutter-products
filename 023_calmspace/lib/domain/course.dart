import 'package:calmspace/core/core.dart';

import 'practice.dart';

class Lesson extends Equatable {
  const Lesson({
    required this.title,
    required this.minutes,
    required this.steps,
  });

  final String title;
  final int minutes;
  final List<String> steps;

  @override
  List<Object?> get props => [title, minutes, steps];
}

class Course extends Entity {
  const Course({
    required this.id,
    required this.title,
    required this.summary,
    required this.guide,
    required this.color,
    required this.lessons,
  });

  @override
  final String id;
  final String title;
  final String summary;
  final String guide;
  final int color;
  final List<Lesson> lessons;

  @override
  List<Object?> get props => [id, title, summary, guide, color, lessons];
}

enum LessonStatus { done, open, tomorrow, locked }

/// Progress through a course, derived from what was practised. A lesson opens
/// the day after the one before it, so that each has time to settle.
class CourseProgress {
  CourseProgress(this.course, List<Sitting> sittings, DateTime now)
    : _today = now.dateOnly {
    for (final s in sittings) {
      if (s.courseId != course.id || s.lesson == null) continue;
      final first = _doneOn[s.lesson!];
      if (first == null || s.date.isBefore(first)) _doneOn[s.lesson!] = s.date;
    }
  }

  final Course course;
  final DateTime _today;
  final Map<int, DateTime> _doneOn = {};

  int get completed =>
      _doneOn.keys.where((i) => i < course.lessons.length).length;

  bool get started => completed > 0;
  bool get finished => completed == course.lessons.length;
  double get value => completed / course.lessons.length;

  /// Index of the next lesson to take, or null when finished.
  int? get next {
    for (var i = 0; i < course.lessons.length; i++) {
      if (!_doneOn.containsKey(i)) return i;
    }
    return null;
  }

  LessonStatus status(int index) {
    if (_doneOn.containsKey(index)) return LessonStatus.done;
    if (index == 0) return LessonStatus.open;
    final previous = _doneOn[index - 1];
    if (previous == null) return LessonStatus.locked;
    return previous.dateOnly.isBefore(_today)
        ? LessonStatus.open
        : LessonStatus.tomorrow;
  }
}
