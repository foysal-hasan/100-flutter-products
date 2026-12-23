import 'dart:math' as math;

import 'package:habitloop/core/core.dart';

import 'habit.dart';
import 'schedule.dart';

/// Exponentially smoothed success from 0 to 1 for each of the last [days] days.
/// It grows slowly and forgives single misses, unlike a streak.
List<double> strengthSeries(
  Habit habit,
  DateTime today,
  List<Pause> pauses, {
  int days = 90,
}) {
  final keep = math
      .pow(0.5, math.sqrt(habit.schedule.frequency) / 13)
      .toDouble();
  final first = habit.createdAt.dateOnly;
  final length = daysBetween(first, today) + 1;
  var score = 0.0;
  final series = <double>[];
  for (var i = 0; i < length; i++) {
    final day = addDays(first, i);
    final value = switch (habit.schedule.type) {
      ScheduleType.perWeek =>
        habit.isSkipped(day, pauses)
            ? null
            : (_doneInLastWeek(habit, day) / habit.schedule.count).clamp(
                0.0,
                1.0,
              ),
      _ => switch (habit.statusOn(day, today, pauses)) {
        DayStatus.done => 1.0,
        DayStatus.missed => 0.0,
        _ => null,
      },
    };
    if (value != null) score = score * keep + value * (1 - keep);
    if (i >= length - days) series.add(score);
  }
  return series;
}

int _doneInLastWeek(Habit habit, DateTime day) => [
  for (var i = 0; i < 7; i++)
    if (!addDays(day, -i).isBefore(habit.createdAt.dateOnly) &&
        habit.isDone(addDays(day, -i)))
      i,
].length;
