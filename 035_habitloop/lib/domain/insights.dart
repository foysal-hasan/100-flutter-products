import 'package:habitloop/core/core.dart';

import 'habit.dart';
import 'schedule.dart';
import 'streaks.dart';

/// Mood and note of a day. Its id is the date, so each day has one.
class CheckIn extends Entity {
  const CheckIn({required this.day, required this.mood, this.note = ''});

  static String idFor(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

  @override
  String get id => idFor(day);
  final DateTime day;

  /// 1 (rough) to 5 (great).
  final int mood;
  final String note;

  @override
  List<Object?> get props => [day, mood, note];
}

/// Average mood on days with the habit minus days without it.
class MoodLink extends Equatable {
  const MoodLink(this.habit, this.difference);

  final Habit habit;
  final double difference;

  @override
  List<Object?> get props => [habit, difference];
}

/// Habits whose days differ in mood by at least [threshold], strongest first.
/// Needs five days on both sides to say anything.
List<MoodLink> moodLinks(
  Iterable<Habit> habits,
  Iterable<CheckIn> checkIns, {
  double threshold = 0.3,
}) {
  double average(List<int> moods) =>
      moods.reduce((a, b) => a + b) / moods.length;
  final links = <MoodLink>[];
  for (final habit in habits.where((h) => h.kind != HabitKind.limit)) {
    final withHabit = <int>[];
    final without = <int>[];
    for (final c in checkIns) {
      if (c.day.dateOnly.isBefore(habit.createdAt.dateOnly)) continue;
      (habit.isDone(c.day) ? withHabit : without).add(c.mood);
    }
    if (withHabit.length < 5 || without.length < 5) continue;
    final difference = average(withHabit) - average(without);
    if (difference.abs() >= threshold) links.add(MoodLink(habit, difference));
  }
  return links
    ..sort((a, b) => b.difference.abs().compareTo(a.difference.abs()));
}

/// Success rate by weekday over the last [weeks] weeks, Monday first. Null for
/// days without anything due.
List<double?> weekdayRates(
  List<Habit> habits,
  DateTime today,
  List<Pause> pauses, {
  int weeks = 8,
}) {
  final done = List.filled(7, 0);
  final due = List.filled(7, 0);
  for (var i = 1; i <= weeks * 7; i++) {
    final day = addDays(today, -i);
    final t = tally(habits, day, today, pauses);
    done[day.weekday - 1] += t.done;
    due[day.weekday - 1] += t.due;
  }
  return [for (var d = 0; d < 7; d++) due[d] == 0 ? null : done[d] / due[d]];
}

class WeekReview extends Equatable {
  const WeekReview({
    required this.start,
    required this.rate,
    required this.previousRate,
    required this.perfectDays,
    required this.rows,
    required this.mood,
  });

  factory WeekReview.of(
    List<Habit> habits,
    List<CheckIn> checkIns,
    DateTime start,
    DateTime today,
    List<Pause> pauses,
  ) {
    final rows = <(Habit, int, int)>[];
    for (final habit in habits) {
      final (done, due) = _week(habit, start, today, pauses);
      if (due > 0) rows.add((habit, done, due));
    }
    final days = [
      for (var i = 0; i < 7; i++)
        if (!addDays(start, i).isAfter(today)) addDays(start, i),
    ];
    final moods = [
      for (final c in checkIns)
        if (days.any(c.day.isSameDay)) c.mood,
    ];
    return WeekReview(
      start: start,
      rate: _rate(rows),
      previousRate: _rate([
        for (final habit in habits)
          if (_week(habit, addDays(start, -7), today, pauses) case (
            final done,
            final due,
          ) when due > 0)
            (habit, done, due),
      ]),
      perfectDays: days.where((d) {
        final t = tally(habits, d, today, pauses);
        return t.due > 0 && t.done == t.due;
      }).length,
      rows: rows..sort((a, b) => (b.$2 / b.$3).compareTo(a.$2 / a.$3)),
      mood: moods.isEmpty ? null : moods.reduce((a, b) => a + b) / moods.length,
    );
  }

  final DateTime start;

  /// Share of due habits that were done. Null when nothing was due.
  final double? rate;
  final double? previousRate;
  final int perfectDays;

  /// Habit, times done and times due; best first.
  final List<(Habit, int, int)> rows;
  final double? mood;

  double? get change =>
      rate == null || previousRate == null ? null : rate! - previousRate!;

  static double? _rate(List<(Habit, int, int)> rows) {
    final due = rows.fold(0, (sum, r) => sum + r.$3);
    return due == 0 ? null : rows.fold(0, (sum, r) => sum + r.$2) / due;
  }

  static (int, int) _week(
    Habit habit,
    DateTime start,
    DateTime today,
    List<Pause> pauses,
  ) {
    if (habit.schedule.type == ScheduleType.perWeek) {
      if (addDays(start, 6).isBefore(habit.createdAt.dateOnly) ||
          start.isAfter(today)) {
        return (0, 0);
      }
      final done = habit.doneInWeek(start);
      return (done.clamp(0, habit.schedule.count), habit.schedule.count);
    }
    var done = 0;
    var due = 0;
    for (var i = 0; i < 7; i++) {
      final t = tally([habit], addDays(start, i), today, pauses);
      done += t.done;
      due += t.due;
    }
    return (done, due);
  }

  @override
  List<Object?> get props => [
    start,
    rate,
    previousRate,
    perfectDays,
    rows,
    mood,
  ];
}

class Award extends Equatable {
  const Award(this.title, this.description, this.current, this.target);

  final String title;
  final String description;
  final int current;
  final int target;

  bool get isEarned => current >= target;
  double get progress => (current / target).clamp(0, 1);

  @override
  List<Object?> get props => [title, description, current, target];
}

List<Award> awards(
  List<Habit> habits,
  List<CheckIn> checkIns,
  DateTime today,
  List<Pause> pauses,
  int challengesWon,
) {
  var best = 0;
  var bestWeeks = 0;
  for (final habit in habits.where((h) => h.kind != HabitKind.limit)) {
    final streak = bestStreak(habit, today, pauses);
    if (streak.inWeeks) {
      if (streak.length > bestWeeks) bestWeeks = streak.length;
    } else if (streak.length > best) {
      best = streak.length;
    }
  }
  final total = habits
      .where((h) => h.kind != HabitKind.limit)
      .fold(0, (sum, h) => sum + h.totalDone);
  final perfect = [
    for (var i = 0; i < 180; i++)
      if (tally(habits, addDays(today, -i), today, pauses) case (
        :final done,
        :final due,
      ) when due > 0 && done == due)
        i,
  ].length;
  return [
    Award('First loop', 'Complete a habit once', total, 1),
    Award('One week', '7 days in a row', best, 7),
    Award('Three weeks', '21 days in a row', best, 21),
    Award('Second nature', '66 days in a row', best, 66),
    Award('Hundred', '100 days in a row', best, 100),
    Award('Steady weeks', 'Meet a weekly goal 8 weeks running', bestWeeks, 8),
    Award('Perfect day', 'Finish everything on one day', perfect, 1),
    Award('Ten perfect days', 'Finish everything on 10 days', perfect, 10),
    Award('Five hundred', '500 habits completed', total, 500),
    Award('Two thousand', '2,000 habits completed', total, 2000),
    Award('Challenger', 'Win 3 challenges', challengesWon, 3),
    Award('Self-aware', 'Check in on 30 days', checkIns.length, 30),
  ];
}
