import 'dart:math' as math;

import 'package:sleepwell/core/core.dart';

import 'night.dart';
import 'schedule.dart';

double average(Iterable<num> values) => values.isEmpty
    ? 0
    : values.fold<double>(0, (s, v) => s + v) / values.length;

List<Night> newestFirst(List<Night> nights) =>
    [...nights]..sort((a, b) => b.wakeTime.compareTo(a.wakeTime));

/// Minutes from noon, so times either side of midnight stay adjacent.
int _fromNoon(DateTime time) => (time.hour * 60 + time.minute - 720) % 1440;

/// Mean distance in minutes from the average bedtime; lower is steadier.
int bedtimeVariation(List<Night> nights) {
  final minutes = nights.map((n) => _fromNoon(n.bedtime)).toList();
  final mean = average(minutes);
  return average(minutes.map((m) => (m - mean).abs())).round();
}

/// Minutes of sleep owed over the last two weeks. Naps and long nights pay it
/// back; days without a record are left out, and a surplus is not saved up.
int sleepDebt(
  List<Night> nights,
  List<Nap> naps,
  int goalMinutes,
  DateTime now,
) {
  final from = DateTime(now.year, now.month, now.day - 13);
  final recent = [
    for (final n in nights)
      if (!n.wakeTime.isBefore(from) && !n.wakeTime.isAfter(now)) n,
  ]..sort((a, b) => a.wakeTime.compareTo(b.wakeTime));
  var debt = 0;
  for (final night in recent) {
    final napped = naps
        .where((n) => n.start.isSameDay(night.wakeTime))
        .fold<int>(0, (s, n) => s + n.minutes);
    debt = math.max(0, debt + goalMinutes - night.asleep.inMinutes - napped);
  }
  return debt;
}

/// Running debt per night over the last two weeks, oldest first.
List<double> debtCurve(
  List<Night> nights,
  List<Nap> naps,
  int goalMinutes,
  DateTime now,
) => [
  for (var i = 13; i >= 0; i--)
    sleepDebt(
          [
            for (final n in nights)
              if (!n.wakeTime.isBefore(
                DateTime(now.year, now.month, now.day - 13),
              ))
                n,
          ],
          naps,
          goalMinutes,
          DateTime(now.year, now.month, now.day - i, 23, 59),
        ) /
        60,
];

/// Difference in minutes between the middle of sleep on free and work days.
/// Null until there are at least two of each.
int? socialJetlag(List<Night> nights, SleepPlan plan) {
  int middle(Night n) => _fromNoon(n.bedtime.add(n.duration ~/ 2));
  final free = nights.where((n) => plan.isFree(n.wakeTime)).map(middle);
  final work = nights.where((n) => !plan.isFree(n.wakeTime)).map(middle);
  if (free.length < 2 || work.length < 2) return null;
  return (average(free) - average(work)).round();
}

class FactorEffect extends Equatable {
  const FactorEffect(this.factor, this.points, this.nights);

  final Factor factor;

  /// Difference in average score between nights with and without it.
  final double points;
  final int nights;

  @override
  List<Object?> get props => [factor, points, nights];
}

/// Compares nights with and without each factor, strongest effect first. Both
/// groups need [minimum] nights before a comparison is shown.
List<FactorEffect> factorEffects(
  List<Night> nights,
  double goalHours, {
  int minimum = 3,
}) => [
  for (final factor in Factor.values)
    ?_effect(nights, factor, goalHours, minimum),
]..sort((a, b) => b.points.abs().compareTo(a.points.abs()));

FactorEffect? _effect(
  List<Night> nights,
  Factor factor,
  double goalHours,
  int minimum,
) {
  final on = nights.where((n) => n.factors.contains(factor)).toList();
  final off = nights.where((n) => !n.factors.contains(factor)).toList();
  if (on.length < minimum || off.length < minimum) return null;
  double mean(List<Night> list) =>
      average(list.map((n) => n.scoreFor(goalHours)));
  return FactorEffect(factor, mean(on) - mean(off), on.length);
}

/// Monday-to-Sunday summary by wake-up day.
class WeekReport {
  WeekReport(List<Night> nights, DateTime anyDay, this.goalHours)
    : start = DateTime(
        anyDay.year,
        anyDay.month,
        anyDay.day - (anyDay.weekday - 1),
      ),
      nights = [] {
    final end = DateTime(start.year, start.month, start.day + 7);
    this.nights.addAll(
      newestFirst(nights).reversed.where(
        (n) => !n.wakeTime.isBefore(start) && n.wakeTime.isBefore(end),
      ),
    );
  }

  final DateTime start;
  final double goalHours;

  /// Oldest first.
  final List<Night> nights;

  bool get isEmpty => nights.isEmpty;

  Duration get averageSleep =>
      Duration(minutes: average(nights.map((n) => n.asleep.inMinutes)).round());

  int get averageScore =>
      average(nights.map((n) => n.scoreFor(goalHours))).round();

  double get efficiency => average(nights.map((n) => n.efficiency));

  Night get best => nights.reduce(
    (a, b) => b.scoreFor(goalHours) > a.scoreFor(goalHours) ? b : a,
  );

  Night get worst => nights.reduce(
    (a, b) => b.scoreFor(goalHours) < a.scoreFor(goalHours) ? b : a,
  );

  int get onGoal => nights.where((n) => n.hours >= goalHours - 0.5).length;

  /// Asleep hours per weekday, Monday first; zero when nothing was logged.
  List<double> get hoursByDay => [
    for (var day = 1; day <= 7; day++)
      nights
          .where((n) => n.wakeTime.weekday == day)
          .fold<double>(0, (s, n) => s + n.hours),
  ];
}

enum NoticeKind { bedtime, debt, report, best }

class Notice extends Equatable {
  const Notice({
    required this.kind,
    required this.date,
    required this.title,
    required this.body,
    this.nightId,
  });

  final NoticeKind kind;
  final DateTime date;
  final String title;
  final String body;
  final String? nightId;

  @override
  List<Object?> get props => [kind, date, title, body, nightId];
}

/// Notes worth reading, newest first.
List<Notice> buildNotices({
  required List<Night> nights,
  required int debtMinutes,
  required Tonight tonight,
  required SleepPlan plan,
  required DateTime now,
}) {
  final notices = <Notice>[];
  if (now.isAfter(tonight.windDown)) {
    notices.add(
      Notice(
        kind: NoticeKind.bedtime,
        date: tonight.windDown,
        title: 'Time to wind down',
        body:
            'Lights out at ${Fmt.time(tonight.bedtime)} for a ${Fmt.time(tonight.wake)} start.',
      ),
    );
  }
  if (debtMinutes >= 180) {
    notices.add(
      Notice(
        kind: NoticeKind.debt,
        date: now.dateOnly,
        title: 'You owe ${hoursMinutes(Duration(minutes: debtMinutes))}',
        body: 'A few earlier evenings work better than one long lie-in.',
      ),
    );
  }
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  for (var i = 1; i <= 4; i++) {
    final report = WeekReport(
      nights,
      DateTime(monday.year, monday.month, monday.day - 7 * i),
      plan.goalHours,
    );
    if (report.isEmpty) continue;
    notices.add(
      Notice(
        kind: NoticeKind.report,
        date: DateTime(
          report.start.year,
          report.start.month,
          report.start.day + 7,
          8,
        ),
        title: 'Your week from ${Fmt.dayMonth(report.start)}',
        body:
            '${hoursMinutes(report.averageSleep)} a night, score ${report.averageScore}.',
      ),
    );
  }
  var best = 0;
  for (final night in newestFirst(nights).reversed) {
    final score = night.scoreFor(plan.goalHours);
    if (score > best && best > 0) {
      notices.add(
        Notice(
          kind: NoticeKind.best,
          date: night.wakeTime,
          title: 'Your best night so far',
          body: 'Score $score after ${hoursMinutes(night.asleep)} of sleep.',
          nightId: night.id,
        ),
      );
    }
    best = math.max(best, score);
  }
  return notices
    ..removeWhere((n) => n.date.isAfter(now))
    ..sort((a, b) => b.date.compareTo(a.date));
}

String nightsCsv(List<Night> nights) {
  String quote(String v) => '"${v.replaceAll('"', '""')}"';
  return [
    'woke_on,bedtime,wake_time,asleep_min,latency_min,awakenings,awake_min,quality,score,factors,note',
    for (final n in newestFirst(nights))
      [
        dayKey(n.wakeTime),
        n.bedtime.toIso8601String(),
        n.wakeTime.toIso8601String(),
        n.asleep.inMinutes,
        n.latency,
        n.awakenings,
        n.awakeMinutes,
        n.quality,
        n.score,
        quote(n.factors.map((f) => f.label).join('; ')),
        quote(n.note),
      ].join(','),
  ].join('\n');
}
