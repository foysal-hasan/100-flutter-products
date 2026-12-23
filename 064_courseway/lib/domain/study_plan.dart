import 'package:courseway/core/core.dart';

import 'course.dart';
import 'enrolment.dart';

/// When the learner studies.
class StudyRhythm extends Equatable {
  const StudyRhythm({
    this.weekdays = const {
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
    },
    this.minutes = 20,
  });

  /// [DateTime.monday] to [DateTime.sunday].
  final Set<int> weekdays;

  /// Minutes per study day.
  final int minutes;

  int get weeklyMinutes => weekdays.length * minutes;

  @override
  List<Object?> get props => [weekdays, minutes];
}

class PlannedLesson extends Equatable {
  const PlannedLesson({required this.course, required this.lesson});

  final Course course;
  final Lesson lesson;

  @override
  List<Object?> get props => [course.id, lesson.id];
}

class PlannedDay extends Equatable {
  const PlannedDay({required this.date, required this.lessons});

  final DateTime date;
  final List<PlannedLesson> lessons;

  int get minutes => lessons.fold(0, (sum, l) => sum + l.lesson.minutes);

  @override
  List<Object?> get props => [date, lessons];
}

/// Spreads all open lessons over the coming study days. The focus course goes
/// first, then the course that is closest to its end. Because the plan always
/// starts from what is still open, missed days move forward by themselves.
class StudyPlan {
  StudyPlan({
    required List<(Course, Enrolment)> courses,
    required this.rhythm,
    required this.now,
    this.minutesToday = 0,
  }) : days = _build(courses, rhythm, now, minutesToday);

  final StudyRhythm rhythm;
  final DateTime now;

  /// Minutes already studied today; they reduce today's share.
  final int minutesToday;
  final List<PlannedDay> days;

  PlannedDay? get today => days.where((d) => d.date.isSameDay(now)).firstOrNull;

  /// Day on which the last lesson of [courseId] is planned.
  DateTime? finishOf(String courseId) => days
      .where((d) => d.lessons.any((l) => l.course.id == courseId))
      .lastOrNull
      ?.date;

  static List<PlannedDay> _build(
    List<(Course, Enrolment)> courses,
    StudyRhythm rhythm,
    DateTime now,
    int minutesToday,
  ) {
    if (rhythm.weekdays.isEmpty) return const [];
    final ordered = courses.where((c) => c.$2.nextLesson(c.$1) != null).toList()
      ..sort((a, b) {
        if (a.$2.isFocus != b.$2.isFocus) return a.$2.isFocus ? -1 : 1;
        return b.$2.progress(b.$1).compareTo(a.$2.progress(a.$1));
      });
    final queue = [
      for (final (course, enrolment) in ordered)
        for (final lesson in course.lessons)
          if (!enrolment.completed.containsKey(lesson.id))
            PlannedLesson(course: course, lesson: lesson),
    ];
    final days = <PlannedDay>[];
    var date = now.dateOnly;
    while (queue.isNotEmpty) {
      if (rhythm.weekdays.contains(date.weekday)) {
        var room = rhythm.minutes - (date.isSameDay(now) ? minutesToday : 0);
        final picked = <PlannedLesson>[];
        // A lesson longer than the session still gets a day of its own.
        while (queue.isNotEmpty &&
            room > 0 &&
            (queue.first.lesson.minutes <= room || picked.isEmpty)) {
          room -= queue.first.lesson.minutes;
          picked.add(queue.removeAt(0));
        }
        if (picked.isNotEmpty) {
          days.add(PlannedDay(date: date, lessons: picked));
        }
      }
      date = DateTime(date.year, date.month, date.day + 1);
    }
    return days;
  }
}
