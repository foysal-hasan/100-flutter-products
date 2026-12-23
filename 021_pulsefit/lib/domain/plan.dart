import 'package:pulsefit/core/core.dart';

import 'weekly_stats.dart';
import 'workout.dart';

/// Recurring program for one weekday, Monday being 1.
class PlanDay extends Entity {
  const PlanDay({
    required this.weekday,
    required this.programId,
    required this.since,
    this.skipped = const [],
  });

  final int weekday;
  final String programId;

  /// Days before this date are never reported as missed.
  final DateTime since;

  /// Dates the user chose to skip.
  final List<DateTime> skipped;

  @override
  String get id => 'day$weekday';

  bool skippedOn(DateTime day) => skipped.any(day.isSameDay);

  PlanDay toggleSkip(DateTime day) => PlanDay(
    weekday: weekday,
    programId: programId,
    since: since,
    skipped: skippedOn(day)
        ? [
            for (final d in skipped)
              if (!d.isSameDay(day)) d,
          ]
        : [...skipped, day.dateOnly],
  );

  @override
  List<Object?> get props => [weekday, programId, since, skipped];
}

enum DayStatus {
  done('Done'),
  today('Today'),
  upcoming('Upcoming'),
  missed('Missed'),
  skipped('Skipped'),
  rest('Rest');

  const DayStatus(this.label);

  final String label;
}

class PlannedDay extends Equatable {
  const PlannedDay(this.date, this.status, {this.plan, this.log});

  final DateTime date;
  final DayStatus status;
  final PlanDay? plan;

  /// The workout done on this day, if any.
  final WorkoutLog? log;

  @override
  List<Object?> get props => [date, status, plan, log];
}

/// Merges the recurring plan with what was logged in the week of [now].
List<PlannedDay> planWeek(
  List<PlanDay> plan,
  List<WorkoutLog> logs,
  DateTime now,
) {
  final start = startOfWeek(now);
  final today = now.dateOnly;
  return [
    for (var i = 0; i < 7; i++)
      _day(DateTime(start.year, start.month, start.day + i), plan, logs, today),
  ];
}

PlannedDay _day(
  DateTime date,
  List<PlanDay> plan,
  List<WorkoutLog> logs,
  DateTime today,
) {
  final entry = plan.where((p) => p.weekday == date.weekday).firstOrNull;
  final sameDay = logs.where((l) => l.date.isSameDay(date));
  final log =
      sameDay.where((l) => l.programId == entry?.programId).firstOrNull ??
      sameDay.firstOrNull;
  final status = log != null
      ? DayStatus.done
      : entry == null
      ? DayStatus.rest
      : entry.skippedOn(date)
      ? DayStatus.skipped
      : date == today
      ? DayStatus.today
      : date.isAfter(today)
      ? DayStatus.upcoming
      : date.isBefore(entry.since.dateOnly)
      ? DayStatus.rest
      : DayStatus.missed;
  return PlannedDay(date, status, plan: entry, log: log);
}
