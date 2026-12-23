import 'package:classmate/core/core.dart';

/// A planned or completed block of study time.
class StudySession extends Entity {
  const StudySession({
    required this.id,
    required this.courseId,
    required this.title,
    required this.start,
    required this.minutes,
    this.examId,
    this.isDone = false,
  });

  @override
  final String id;
  final String courseId;
  final String title;
  final DateTime start;
  final int minutes;

  /// Set when created by an exam revision plan.
  final String? examId;
  final bool isDone;

  StudySession copyWith({bool? isDone}) => StudySession(
    id: id,
    courseId: courseId,
    title: title,
    start: start,
    minutes: minutes,
    examId: examId,
    isDone: isDone ?? this.isDone,
  );

  @override
  List<Object?> get props => [
    id,
    courseId,
    title,
    start,
    minutes,
    examId,
    isDone,
  ];
}

/// First day of the week containing [day]. [firstWeekday] is ISO, Monday is 1.
DateTime weekStart(DateTime day, {int firstWeekday = 1}) =>
    DateTime(day.year, day.month, day.day - (day.weekday - firstWeekday) % 7);

/// Completed minutes for each of the seven days from [start].
List<int> minutesPerDay(Iterable<StudySession> sessions, DateTime start) => [
  for (var i = 0; i < 7; i++)
    sessions
        .where(
          (s) =>
              s.isDone &&
              s.start.isSameDay(
                DateTime(start.year, start.month, start.day + i),
              ),
        )
        .fold(0, (sum, s) => sum + s.minutes),
];

/// Consecutive days with completed study up to [now]. Today only counts when
/// studied, but does not break the streak before it ends.
int studyStreak(Iterable<StudySession> sessions, DateTime now) {
  final days = {
    for (final s in sessions)
      if (s.isDone) s.start.dateOnly,
  };
  var streak = 0;
  var offset = days.contains(now.dateOnly) ? 0 : 1;
  while (days.contains(DateTime(now.year, now.month, now.day - offset))) {
    streak++;
    offset++;
  }
  return streak;
}

/// `1h 25m`, `45m`
String durationLabel(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}
