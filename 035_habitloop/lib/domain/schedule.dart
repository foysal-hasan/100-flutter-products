import 'package:habitloop/core/core.dart';

enum ScheduleType {
  weekdays('On chosen days'),
  perWeek('Some days a week'),
  interval('Every few days');

  const ScheduleType(this.label);

  final String label;
}

/// When a habit is due.
class Schedule extends Equatable {
  const Schedule.weekdays(this.days) : type = ScheduleType.weekdays, count = 0;

  /// Any [count] days of a week.
  const Schedule.perWeek(this.count)
    : type = ScheduleType.perWeek,
      days = const {};

  /// Every [count] days, counted from the day the habit was created.
  const Schedule.interval(this.count)
    : type = ScheduleType.interval,
      days = const {};

  static const daily = Schedule.weekdays({1, 2, 3, 4, 5, 6, 7});

  final ScheduleType type;

  /// Days from 1 (Monday) to 7 (Sunday).
  final Set<int> days;
  final int count;

  /// Average share of days on which the habit is due.
  double get frequency => switch (type) {
    ScheduleType.weekdays => days.length / 7,
    ScheduleType.perWeek => count / 7,
    ScheduleType.interval => 1 / count,
  };

  String get label {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return switch (type) {
      ScheduleType.perWeek =>
        count == 1 ? 'Once a week' : '$count times a week',
      ScheduleType.interval =>
        count == 2 ? 'Every other day' : 'Every $count days',
      _ when days.length == 7 => 'Every day',
      _ when days.length == 5 && !days.contains(6) && !days.contains(7) =>
        'Weekdays',
      _ when days.length == 2 && days.contains(6) && days.contains(7) =>
        'Weekends',
      _ => (days.toList()..sort()).map((d) => names[d - 1]).join(', '),
    };
  }

  @override
  List<Object?> get props => [type, days, count];
}

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Calendar days from [a] to [b], unaffected by daylight saving.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Monday of the week of [day].
DateTime weekOf(DateTime day) => addDays(day, 1 - day.weekday);
