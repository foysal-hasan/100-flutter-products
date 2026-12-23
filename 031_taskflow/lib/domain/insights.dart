import 'package:taskflow/core/core.dart';

import 'task.dart';

/// Completed counts per day for the [days] days ending on [now], oldest first.
List<int> completionsPerDay(List<Task> tasks, DateTime now, {int days = 7}) {
  final counts = <DateTime, int>{};
  for (final task in tasks) {
    final day = task.completedAt?.dateOnly;
    if (day != null) counts[day] = (counts[day] ?? 0) + 1;
  }
  return [
    for (var i = days - 1; i >= 0; i--)
      counts[DateTime(now.year, now.month, now.day - i)] ?? 0,
  ];
}

/// Consecutive days with at least [goal] completions. Today only extends the
/// streak; it does not break it while the day is still running.
int goalStreak(List<Task> tasks, DateTime now, int goal) {
  final days = completionsPerDay(tasks, now, days: 366).reversed.toList();
  var streak = days.first >= goal ? 1 : 0;
  for (final count in days.skip(1)) {
    if (count < goal) break;
    streak++;
  }
  return streak;
}

/// Share of completed, dated tasks finished on or before their due day.
double onTimeRate(Iterable<Task> tasks) {
  final dated = tasks.where((t) => t.isDone && t.due != null).toList();
  if (dated.isEmpty) return 0;
  return dated
          .where((t) => !t.completedAt!.dateOnly.isAfter(t.due!.dateOnly))
          .length /
      dated.length;
}

/// Completions by weekday, Monday first.
List<int> completionsByWeekday(Iterable<Task> tasks) {
  final counts = List.filled(7, 0);
  for (final task in tasks.where((t) => t.isDone)) {
    counts[task.completedAt!.weekday - 1]++;
  }
  return counts;
}

/// Tasks completed since the start of the [days]-day window ending on [now].
List<Task> completedWithin(List<Task> tasks, DateTime now, int days) {
  final start = DateTime(now.year, now.month, now.day - days + 1);
  return tasks
      .where((t) => t.isDone && !t.completedAt!.isBefore(start))
      .toList();
}

/// Completed tasks grouped by day, most recent first.
List<(DateTime, List<Task>)> logbook(Iterable<Task> tasks) {
  final groups = <DateTime, List<Task>>{};
  for (final task in tasks.where((t) => t.isDone)) {
    (groups[task.completedAt!.dateOnly] ??= []).add(task);
  }
  return [
    for (final day in groups.keys.toList()..sort((a, b) => b.compareTo(a)))
      (
        day,
        groups[day]!..sort((a, b) => b.completedAt!.compareTo(a.completedAt!)),
      ),
  ];
}
