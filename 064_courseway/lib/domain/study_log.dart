import 'package:courseway/core/core.dart';

/// Study time, recorded when a lesson is finished.
class StudyEntry extends Entity {
  const StudyEntry({
    required this.id,
    required this.courseId,
    required this.lessonId,
    required this.at,
    required this.minutes,
  });

  @override
  final String id;
  final String courseId;
  final String lessonId;
  final DateTime at;
  final int minutes;

  @override
  List<Object?> get props => [id, courseId, lessonId, at, minutes];
}

DateTime daysBefore(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

DateTime mondayOf(DateTime day) => daysBefore(day, day.weekday - 1);

class StudyStats {
  const StudyStats(this.log);

  final List<StudyEntry> log;

  int get totalMinutes => log.fold(0, (sum, e) => sum + e.minutes);

  int minutesOn(DateTime day) => log
      .where((e) => e.at.isSameDay(day))
      .fold(0, (sum, e) => sum + e.minutes);

  int minutesInWeek(DateTime day) {
    final start = mondayOf(day);
    final end = daysBefore(start, -7);
    return log
        .where((e) => !e.at.isBefore(start) && e.at.isBefore(end))
        .fold(0, (sum, e) => sum + e.minutes);
  }

  /// Weeks in a row with at least [goal] minutes. The running week only
  /// counts once its goal is reached and never breaks the streak.
  int weekStreak(DateTime now, int goal) {
    if (goal <= 0) return 0;
    var week = mondayOf(now);
    var count = minutesInWeek(week) >= goal ? 1 : 0;
    week = daysBefore(week, 7);
    while (minutesInWeek(week) >= goal) {
      count++;
      week = daysBefore(week, 7);
    }
    return count;
  }

  Map<String, int> minutesByCourse() {
    final result = <String, int>{};
    for (final entry in log) {
      result[entry.courseId] = (result[entry.courseId] ?? 0) + entry.minutes;
    }
    return result;
  }
}
