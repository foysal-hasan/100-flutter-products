import 'dart:math' as math;

import 'package:stridemap/core/core.dart';

import 'run.dart';

/// Distances tracked as personal bests.
const recordDistances = [1, 3, 5, 10, 15, 21];

/// Fastest [km] stretch inside [run].
class Effort extends Equatable {
  const Effort({required this.km, required this.seconds, required this.run});

  final int km;
  final int seconds;
  final Run run;

  double get pace => seconds / km;

  @override
  List<Object?> get props => [km, seconds, run];
}

/// Best time over [km] consecutive splits. Runs without splits count at their
/// average pace.
int? runEffort(Run run, int km) {
  if (run.distanceKm < km) return null;
  if (run.splits.length < km) return (run.paceSeconds * km).round();
  int? best;
  for (var i = 0; i + km <= run.splits.length; i++) {
    final time = run.splits.skip(i).take(km).fold(0, (sum, s) => sum + s);
    best = best == null ? time : math.min(best, time);
  }
  return best;
}

Effort? bestEffort(Iterable<Run> runs, int km) {
  Effort? best;
  for (final run in runs) {
    final time = runEffort(run, km);
    if (time != null && (best == null || time < best.seconds)) {
      best = Effort(km: km, seconds: time, run: run);
    }
  }
  return best;
}

/// Every effort that set a new best over [km], oldest first.
List<Effort> recordHistory(Iterable<Run> runs, int km) {
  final ordered = [...runs]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final records = <Effort>[];
  for (final run in ordered) {
    final time = runEffort(run, km);
    if (time != null && (records.isEmpty || time < records.last.seconds)) {
      records.add(Effort(km: km, seconds: time, run: run));
    }
  }
  return records;
}

/// Bests that [run] beats, compared with [others]. A first-ever distance does
/// not count as a record.
List<Effort> newRecords(Run run, Iterable<Run> others) {
  final previous = others.where((r) => r.id != run.id);
  return [
    for (final km in recordDistances)
      if (runEffort(run, km) case final time?)
        if (bestEffort(previous, km) case final best? when time < best.seconds)
          Effort(km: km, seconds: time, run: run),
  ];
}

Run? longestRun(List<Run> runs) => runs.isEmpty
    ? null
    : runs.reduce((a, b) => a.distanceKm >= b.distanceKm ? a : b);

double totalKm(Iterable<Run> runs) =>
    runs.fold(0, (sum, r) => sum + r.distanceKm);

int totalSeconds(Iterable<Run> runs) =>
    runs.fold(0, (sum, r) => sum + r.seconds);

/// First day of the week containing [date]. [firstDay] uses [DateTime.monday]
/// style numbering.
DateTime weekStart(DateTime date, int firstDay) =>
    DateTime(date.year, date.month, date.day - (date.weekday - firstDay) % 7);

List<Run> runsBetween(Iterable<Run> runs, DateTime from, DateTime to) => [
  for (final run in runs)
    if (!run.startedAt.isBefore(from) && run.startedAt.isBefore(to)) run,
];

/// Distance for each day of the week starting at [start].
List<double> weekDays(Iterable<Run> runs, DateTime start) => [
  for (var i = 0; i < 7; i++)
    totalKm(
      runs.where(
        (r) => r.startedAt.isSameDay(
          DateTime(start.year, start.month, start.day + i),
        ),
      ),
    ),
];

/// Totals for the last [count] weeks, oldest first; the last is the current.
List<({DateTime start, double km, int runs})> weeklyTotals(
  Iterable<Run> runs,
  DateTime now, {
  required int count,
  required int firstDay,
}) {
  final current = weekStart(now, firstDay);
  return [
    for (var i = count - 1; i >= 0; i--)
      () {
        final start = DateTime(
          current.year,
          current.month,
          current.day - i * 7,
        );
        final week = runsBetween(
          runs,
          start,
          DateTime(start.year, start.month, start.day + 7),
        );
        return (start: start, km: totalKm(week), runs: week.length);
      }(),
  ];
}

/// Consecutive weeks with at least one run. An empty current week does not
/// break the streak.
int weekStreak(Iterable<Run> runs, DateTime now, int firstDay) {
  final weeks = {for (final r in runs) weekStart(r.startedAt, firstDay)};
  var cursor = weekStart(now, firstDay);
  if (!weeks.contains(cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 7);
  }
  var streak = 0;
  while (weeks.contains(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 7);
  }
  return streak;
}

/// Last seven days against the average week of the 28 days before them.
/// Null without earlier running.
double? loadChange(Iterable<Run> runs, DateTime now) {
  final today = now.dateOnly;
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  final recent = totalKm(runsBetween(runs, day(-6), day(1)));
  final usual = totalKm(runsBetween(runs, day(-34), day(-6))) / 4;
  return usual == 0 ? null : recent / usual - 1;
}

Map<RunType, double> kmByType(Iterable<Run> runs) => {
  for (final type in RunType.values)
    if (totalKm(runs.where((r) => r.type == type)) case final km when km > 0)
      type: km,
};

/// Riegel's formula, using the most favourable recent effort of 3 km or more.
/// Null when there is no such effort in the last 90 days.
int? predictSeconds(Iterable<Run> runs, double km, DateTime now) {
  final recent = runsBetween(
    runs,
    DateTime(now.year, now.month, now.day - 90),
    DateTime(now.year, now.month, now.day + 1),
  );
  double? best;
  for (final distance in recordDistances.where((d) => d >= 3)) {
    final effort = bestEffort(recent, distance);
    if (effort == null) continue;
    final predicted = effort.seconds * math.pow(km / distance, 1.06).toDouble();
    best = best == null ? predicted : math.min(best, predicted);
  }
  return best?.round();
}
