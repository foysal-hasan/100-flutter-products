import 'package:staffly/core/core.dart';

import 'employee.dart';
import 'leave_request.dart';

/// Break deducted at least when working longer than six hours.
const minimumBreak = 30;

class TimeEntry extends Entity {
  const TimeEntry({
    required this.id,
    required this.employeeId,
    required this.start,
    this.end,
    this.breakMinutes = 0,
    this.remote = false,
    this.note = '',
  });

  @override
  final String id;
  final String employeeId;
  final DateTime start;

  /// Null while the clock runs.
  final DateTime? end;
  final int breakMinutes;
  final bool remote;
  final String note;

  bool get isRunning => end == null;

  /// Time worked until [now] or the end, without breaks. Shifts above six
  /// hours lose at least [minimumBreak] minutes.
  Duration worked(DateTime now) {
    final gross = (end ?? now).difference(start);
    if (gross.isNegative) return Duration.zero;
    final pause = gross.inMinutes > 360 && breakMinutes < minimumBreak
        ? minimumBreak
        : breakMinutes;
    final net = gross - Duration(minutes: pause);
    return net.isNegative ? Duration.zero : net;
  }

  /// Still running on a later day: the person forgot to clock out.
  bool isForgotten(DateTime now) => isRunning && !start.isSameDay(now);

  bool overlaps(TimeEntry other) {
    final far = DateTime(9999);
    return id != other.id &&
        employeeId == other.employeeId &&
        start.isBefore(other.end ?? far) &&
        other.start.isBefore(end ?? far);
  }

  TimeEntry stop(DateTime at, int breakMinutes) => TimeEntry(
    id: id,
    employeeId: employeeId,
    start: start,
    end: at,
    breakMinutes: breakMinutes,
    remote: remote,
    note: note,
  );

  @override
  List<Object?> get props => [
    id,
    employeeId,
    start,
    end,
    breakMinutes,
    remote,
    note,
  ];
}

/// Why an entry cannot be saved, or null when it is fine.
String? timeProblem(
  TimeEntry entry,
  Iterable<TimeEntry> entries,
  DateTime now,
) {
  final end = entry.end;
  if (entry.start.isAfter(now) || end != null && end.isAfter(now)) {
    return 'Times cannot be in the future.';
  }
  if (end != null && !end.isAfter(entry.start)) {
    return 'The end has to be after the start.';
  }
  if (end != null && end.difference(entry.start).inHours >= 16) {
    return 'An entry cannot be longer than 16 hours.';
  }
  if (end != null &&
      end.difference(entry.start).inMinutes <= entry.breakMinutes) {
    return 'The break is longer than the work.';
  }
  if (entries.any(entry.overlaps)) return 'This overlaps with another entry.';
  return null;
}

/// Timesheets close two weeks after the week ends.
bool isLocked(DateTime day, DateTime now) =>
    weekStart(now).difference(weekStart(day)).inDays > 15;

DateTime weekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - day.weekday + 1);

class WeekSummary extends Equatable {
  const WeekSummary(this.days, this.target);

  /// Worked time from Monday to Sunday.
  final List<Duration> days;
  final Duration target;

  Duration get total => days.fold(Duration.zero, (sum, d) => sum + d);

  /// Positive for overtime.
  Duration get difference => total - target;

  @override
  List<Object?> get props => [days, target];
}

/// Hours of one week. The target drops by one fifth of the weekly hours for
/// every public holiday and approved leave day, by a tenth for half days.
WeekSummary weekSummary(
  Employee employee,
  DateTime monday, {
  required Iterable<TimeEntry> entries,
  required Iterable<LeaveRequest> requests,
  required Iterable<PublicHoliday> holidays,
  required DateTime now,
}) {
  final own = entries.where((e) => e.employeeId == employee.id).toList();
  final days = [
    for (var i = 0; i < 7; i++)
      own
          .where(
            (e) => e.start.isSameDay(
              DateTime(monday.year, monday.month, monday.day + i),
            ),
          )
          .fold(Duration.zero, (sum, e) => sum + e.worked(now)),
  ];
  final daily = employee.weeklyHours * 60 / 5;
  var minutes = 0.0;
  for (var i = 0; i < 5; i++) {
    final day = DateTime(monday.year, monday.month, monday.day + i);
    if (holidays.any((h) => h.date.isSameDay(day))) continue;
    final leave = requests
        .where(
          (r) =>
              r.employeeId == employee.id &&
              r.status == LeaveStatus.approved &&
              r.covers(day),
        )
        .firstOrNull;
    minutes += leave == null
        ? daily
        : leave.halfDay
        ? daily / 2
        : 0;
  }
  return WeekSummary(days, Duration(minutes: minutes.round()));
}

/// `7h 30m`, with a sign when [signed].
String formatHours(Duration duration, {bool signed = false}) {
  final minutes = duration.inMinutes.abs();
  final sign = duration.isNegative && minutes > 0
      ? '−'
      : signed && minutes > 0
      ? '+'
      : '';
  final rest = minutes % 60;
  return '$sign${minutes ~/ 60}h${rest == 0 ? '' : ' ${rest}m'}';
}

enum Presence {
  office('In the office', Icons.apartment_rounded),
  remote('Remote', Icons.home_work_outlined),
  away('On leave', Icons.beach_access_outlined),
  done('Finished', Icons.check_circle_outline_rounded),
  notStarted('Not started', Icons.schedule_rounded);

  const Presence(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Where someone is right now.
Presence presenceOf(
  String employeeId, {
  required Iterable<TimeEntry> entries,
  required Map<String, LeaveRequest> away,
  required DateTime now,
}) {
  final today = entries
      .where((e) => e.employeeId == employeeId && e.start.isSameDay(now))
      .toList();
  final running = today.where((e) => e.isRunning).firstOrNull;
  if (running != null) {
    return running.remote ? Presence.remote : Presence.office;
  }
  if (away.containsKey(employeeId)) return Presence.away;
  return today.isEmpty ? Presence.notStarted : Presence.done;
}
