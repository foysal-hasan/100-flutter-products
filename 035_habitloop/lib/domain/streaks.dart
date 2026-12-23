import 'package:habitloop/core/core.dart';

import 'habit.dart';
import 'schedule.dart';

/// A run of successes. Habits with a weekly quota count weeks, habits due every
/// few days count turns.
class Streak extends Equatable {
  const Streak(this.length, {this.inWeeks = false, this.inTurns = false});

  final int length;
  final bool inWeeks;
  final bool inTurns;

  String get _unit => inWeeks
      ? 'week'
      : inTurns
      ? 'time'
      : 'day';

  /// The unit alone, matching [length].
  String get unit => length == 1 ? _unit : '${_unit}s';

  /// `5-day streak`, or `5 times in a row` for turns.
  String get phrase => length == 0
      ? 'No streak yet'
      : inTurns
      ? '$label in a row'
      : '$length-$_unit streak';

  String get label => '$length $unit';

  @override
  List<Object?> get props => [length, inWeeks, inTurns];
}

/// The run that is still alive on [today]. An open today or a running week does
/// not end it; excused days are passed over.
Streak currentStreak(Habit habit, DateTime today, List<Pause> pauses) {
  final outcomes = _outcomes(habit, today, pauses);
  var length = 0;
  for (final won in outcomes.reversed) {
    if (!won) break;
    length++;
  }
  return _streak(habit, length);
}

Streak bestStreak(Habit habit, DateTime today, List<Pause> pauses) {
  var best = 0;
  var run = 0;
  for (final won in _outcomes(habit, today, pauses)) {
    run = won ? run + 1 : 0;
    if (run > best) best = run;
  }
  return _streak(habit, best);
}

Streak _streak(Habit habit, int length) => Streak(
  length,
  inWeeks: _inWeeks(habit),
  inTurns: habit.schedule.type == ScheduleType.interval,
);

bool _inWeeks(Habit habit) => habit.schedule.type == ScheduleType.perWeek;

/// Settled days or weeks since the habit began, oldest first.
List<bool> _outcomes(Habit habit, DateTime today, List<Pause> pauses) {
  final first = habit.createdAt.dateOnly;
  if (!_inWeeks(habit)) {
    return [
      for (var i = 0; i <= daysBetween(first, today); i++)
        switch (habit.statusOn(addDays(first, i), today, pauses)) {
          DayStatus.done => true,
          DayStatus.missed => false,
          _ => null,
        },
    ].nonNulls.toList();
  }
  final thisWeek = weekOf(today);
  final result = <bool>[];
  for (
    var week = weekOf(first);
    !week.isAfter(thisWeek);
    week = addDays(week, 7)
  ) {
    final days = [for (var i = 0; i < 7; i++) addDays(week, i)];
    final available = days
        .where((d) => !d.isBefore(first) && !habit.isSkipped(d, pauses))
        .length;
    // A week cut short by a pause or by the start asks for what is possible.
    final wanted = available < habit.schedule.count
        ? available
        : habit.schedule.count;
    if (wanted == 0) continue;
    final met = habit.doneInWeek(week) >= wanted;
    if (met || week != thisWeek) result.add(met);
  }
  return result;
}
