import 'dart:math' as math;

import 'package:fastwindow/core/core.dart';

import 'fast.dart';
import 'schedule.dart';

List<Fast> completedFasts(Iterable<Fast> fasts) =>
    fasts.where((f) => !f.isActive).toList()
      ..sort((a, b) => b.end!.compareTo(a.end!));

List<Fast> endedSince(Iterable<Fast> fasts, DateTime from) => [
  for (final fast in completedFasts(fasts))
    if (!fast.end!.isBefore(from)) fast,
];

double _hours(Fast fast) => fast.elapsed(fast.end!).inMinutes / 60;

/// Average length in hours, or null without completed fasts.
double? averageHours(Iterable<Fast> completed) => completed.isEmpty
    ? null
    : completed.fold<double>(0, (sum, f) => sum + _hours(f)) / completed.length;

double? goalRate(Iterable<Fast> completed) => completed.isEmpty
    ? null
    : completed.where((f) => f.reachedGoal(f.end!)).length / completed.length;

/// Days in a row with a fast that reached its goal, ending today or yesterday.
/// The morning after a rest day neither counts nor breaks the streak.
int goalStreak(
  Iterable<Fast> completed,
  DateTime now, [
  Iterable<DayPlan> schedule = const [],
]) {
  final days = {
    for (final f in completed)
      if (f.reachedGoal(f.end!)) f.end!.dateOnly,
  };
  if (days.isEmpty) return 0;
  final first = days.reduce((a, b) => a.isBefore(b) ? a : b);
  final restDays = {
    for (final plan in schedule)
      if (plan.isRest) plan.weekday % 7 + 1,
  };
  var streak = 0;
  for (var i = 0; ; i++) {
    final day = DateTime(now.year, now.month, now.day - i);
    if (day.isBefore(first)) return streak;
    if (days.contains(day)) {
      streak++;
    } else if (i > 0 && !restDays.contains(day.weekday)) {
      return streak;
    }
  }
}

/// Average length by the weekday a fast ended, Monday first.
List<double?> hoursByWeekday(Iterable<Fast> completed) => [
  for (var weekday = 1; weekday <= 7; weekday++)
    averageHours(completed.where((f) => f.end!.weekday == weekday)),
];

/// Usual start as minutes after midnight and the typical deviation from it.
/// Averages on the clock face, so 23:50 and 00:10 meet at midnight.
({int minutes, int spread})? usualStart(Iterable<Fast> completed) {
  if (completed.isEmpty) return null;
  var x = 0.0;
  var y = 0.0;
  final angles = [
    for (final f in completed)
      (f.start.hour * 60 + f.start.minute) / 1440 * math.pi * 2,
  ];
  for (final angle in angles) {
    x += math.cos(angle);
    y += math.sin(angle);
  }
  if (x.abs() + y.abs() < 1e-9) return null;
  final mean = math.atan2(y, x);
  var off = 0.0;
  for (final angle in angles) {
    final gap = (angle - mean).abs() % (math.pi * 2);
    off += math.min(gap, math.pi * 2 - gap);
  }
  int minutes(double angle) => (angle / (math.pi * 2) * 1440).round();
  return (minutes: minutes(mean) % 1440, spread: minutes(off / angles.length));
}

/// Average eating time between consecutive fasts, ignoring gaps over a day.
Duration? averageWindow(Iterable<Fast> fasts) {
  final ordered = [...fasts]..sort((a, b) => a.start.compareTo(b.start));
  final gaps = [
    for (var i = 1; i < ordered.length; i++)
      if (ordered[i - 1].end case final end?)
        if (ordered[i].start.difference(end) case final gap
            when !gap.isNegative && gap.inHours < 24)
          gap.inMinutes,
  ];
  return gaps.isEmpty
      ? null
      : Duration(minutes: gaps.reduce((a, b) => a + b) ~/ gaps.length);
}

/// Average feeling score for shorter and longer fasts than [splitHours].
({double? shorter, double? longer}) feelingByLength(
  Iterable<Fast> completed, {
  double splitHours = 16,
}) {
  double? mean(Iterable<Fast> fasts) {
    final scores = [for (final f in fasts) ?f.feeling?.score];
    return scores.isEmpty
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;
  }

  return (
    shorter: mean(completed.where((f) => _hours(f) < splitHours)),
    longer: mean(completed.where((f) => _hours(f) >= splitHours)),
  );
}

enum FastResult { all, reached, short }

/// Filters and sorts the history.
List<Fast> filterFasts(
  Iterable<Fast> fasts, {
  FastResult result = FastResult.all,
  bool onlyNotes = false,
  bool longestFirst = false,
}) {
  final list = completedFasts(fasts)
      .where(
        (f) => switch (result) {
          FastResult.all => true,
          FastResult.reached => f.reachedGoal(f.end!),
          FastResult.short => !f.reachedGoal(f.end!),
        },
      )
      .where((f) => !onlyNotes || f.note.isNotEmpty)
      .toList();
  if (longestFirst) list.sort((a, b) => _hours(b).compareTo(_hours(a)));
  return list;
}

String fastsToCsv(Iterable<Fast> fasts) {
  String cell(Object? value) {
    var text = '${value ?? ''}';
    // A leading formula character would be executed by spreadsheet software.
    if (text.startsWith(RegExp('[=+@-]'))) text = "'$text";
    return text.contains(RegExp('[",\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  return [
    'start,end,hours,goal_hours,reached,feeling,note',
    for (final f in fasts)
      [
        f.start.toIso8601String(),
        f.end?.toIso8601String(),
        f.isActive ? '' : _hours(f).toStringAsFixed(2),
        f.goalHours,
        f.isActive ? '' : f.reachedGoal(f.end!),
        f.feeling?.label,
        f.note,
      ].map(cell).join(','),
  ].join('\n');
}
