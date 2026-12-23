import 'package:volunteerly/core/core.dart';

import 'commitment.dart';
import 'opportunity.dart';

double totalHours(Iterable<Commitment> items) =>
    items.where((c) => c.isDone).fold(0, (sum, c) => sum + c.hours);

Map<Cause, double> hoursByCause(Iterable<Commitment> items) => {
  for (final cause in Cause.values)
    cause: totalHours(items.where((c) => c.cause == cause)),
};

/// Hours of each month of [year], January first.
List<double> hoursByMonth(Iterable<Commitment> items, int year) => [
  for (var month = 1; month <= 12; month++)
    totalHours(
      items.where((c) => c.start.year == year && c.start.month == month),
    ),
];

/// Totals such as `42 trees planted`, largest first.
List<({String unit, double amount, Cause cause})> outcomes(
  Iterable<Commitment> items,
) {
  final totals = <String, ({double amount, Cause cause})>{};
  for (final c in items) {
    if (!c.isDone || c.impactUnit.isEmpty) continue;
    totals[c.impactUnit] = (
      amount: (totals[c.impactUnit]?.amount ?? 0) + c.impact,
      cause: c.cause,
    );
  }
  return [
    for (final MapEntry(:key, :value) in totals.entries)
      (unit: key, amount: value.amount, cause: value.cause),
  ]..sort((a, b) => b.amount.compareTo(a.amount));
}

class GoalPace {
  const GoalPace({
    required this.done,
    required this.goal,
    required this.perMonth,
  });

  final double done;
  final int goal;

  /// Hours a month still needed, this month included.
  final double perMonth;

  double get progress => goal <= 0 ? 0 : (done / goal).clamp(0.0, 1.0);
}

GoalPace goalPace(Iterable<Commitment> items, int goal, DateTime now) {
  final done = totalHours(items.where((c) => c.start.year == now.year));
  final left = (goal - done).clamp(0, double.infinity);
  return GoalPace(done: done, goal: goal, perMonth: left / (13 - now.month));
}

class ImpactBadge {
  const ImpactBadge(
    this.title,
    this.goal,
    this.icon,
    this.target,
    this.measure,
  );

  final String title;
  final String goal;
  final IconData icon;
  final double target;
  final double Function(List<Commitment> items) measure;

  double value(List<Commitment> items) => measure(items);
  double progress(List<Commitment> items) =>
      (measure(items) / target).clamp(0.0, 1.0);
  bool isEarned(List<Commitment> items) => measure(items) >= target;
}

double _shifts(List<Commitment> items) =>
    items.where((c) => c.isDone).length.toDouble();

double _causes(List<Commitment> items) =>
    hoursByCause(items).values.where((h) => h > 0).length.toDouble();

/// Longest run of consecutive months with at least one finished shift.
double longestMonthRun(List<Commitment> items) {
  final months = {
    for (final c in items)
      if (c.isDone) c.start.year * 12 + c.start.month,
  }.toList()..sort();
  var best = 0;
  var run = 0;
  int? previous;
  for (final m in months) {
    run = previous != null && m == previous + 1 ? run + 1 : 1;
    if (run > best) best = run;
    previous = m;
  }
  return best.toDouble();
}

double _earlyBird(List<Commitment> items) => items
    .where((c) => c.isDone && !c.isManual && c.start.hour < 9)
    .length
    .toDouble();

final impactBadges = [
  const ImpactBadge(
    'First step',
    'Finish 1 shift',
    Icons.directions_walk_rounded,
    1,
    _shifts,
  ),
  const ImpactBadge(
    'Ten strong',
    'Give 10 hours',
    Icons.timer_rounded,
    10,
    totalHours,
  ),
  const ImpactBadge(
    'Quarter century',
    'Give 25 hours',
    Icons.military_tech_rounded,
    25,
    totalHours,
  ),
  const ImpactBadge(
    'Half hundred',
    'Give 50 hours',
    Icons.workspace_premium_rounded,
    50,
    totalHours,
  ),
  ImpactBadge(
    'Tree hugger',
    '10 hours for nature',
    Icons.forest_rounded,
    10,
    (c) => hoursByCause(c)[Cause.nature]!,
  ),
  const ImpactBadge(
    'All-rounder',
    'Help 4 causes',
    Icons.diversity_3_rounded,
    4,
    _causes,
  ),
  const ImpactBadge(
    'Steady hands',
    '4 months in a row',
    Icons.calendar_month_rounded,
    4,
    longestMonthRun,
  ),
  const ImpactBadge(
    'Early bird',
    '3 shifts before 9:00',
    Icons.wb_twilight_rounded,
    3,
    _earlyBird,
  ),
];

/// Reviewed hours in a period, ready to show to a school or employer.
class Certificate {
  const Certificate(this.name, this.from, this.to, this.lines);

  final String name;
  final DateTime from;
  final DateTime to;

  /// Hours per group, most first.
  final List<({String group, int shifts, double hours})> lines;

  double get total => lines.fold(0, (sum, l) => sum + l.hours);

  String asText() => [
    'Volunteer record of $name',
    '${Fmt.date(from)} to ${Fmt.date(to)}',
    '',
    for (final l in lines)
      '${l.group}: ${hoursText(l.hours)} hours in ${l.shifts} ${l.shifts == 1 ? 'shift' : 'shifts'}',
    '',
    'Total: ${hoursText(total)} hours, reviewed by the groups.',
  ].join('\n');
}

/// Counts only hours that passed review. Both days are included.
Certificate certificate(
  Iterable<Commitment> items,
  String name,
  DateTime from,
  DateTime to,
  DateTime now,
) {
  final groups = <String, List<Commitment>>{};
  for (final c in items) {
    final day = c.start.dateOnly;
    if (!c.isApproved(now) || c.isManual) continue;
    if (day.isBefore(from.dateOnly) || day.isAfter(to.dateOnly)) continue;
    (groups[c.group] ??= []).add(c);
  }
  return Certificate(
    name,
    from,
    to,
    [
      for (final MapEntry(:key, :value) in groups.entries)
        (group: key, shifts: value.length, hours: totalHours(value)),
    ]..sort((a, b) => b.hours.compareTo(a.hours)),
  );
}
