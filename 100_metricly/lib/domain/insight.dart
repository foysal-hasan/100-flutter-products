import 'dart:math' as math;

import 'package:metricly/core/core.dart';

import 'metric.dart';
import 'period.dart';

/// A day far away from the same weekday in the weeks before.
class Anomaly extends Equatable {
  const Anomaly(this.metric, this.point, this.expected);

  final Metric metric;
  final Point point;
  final double expected;

  double get difference => change(point.value, expected) ?? 0;

  bool get isGood => metric.lowerIsBetter ? difference < 0 : difference > 0;

  @override
  List<Object?> get props => [metric, point, expected];
}

/// Days in [period] more than three standard deviations, and at least 20%, away
/// from the mean of the same weekday in the eight weeks before. Needs four of
/// those weeks.
List<Anomaly> findAnomalies(
  List<DailyStat> stats,
  Metric metric,
  Period period,
) {
  final history = {
    for (final p in series(
      stats,
      metric,
      Period(addDays(period.start, -56), period.end),
    ))
      p.date: p.value,
  };
  final hasData = {for (final s in stats) s.date};
  final result = <Anomaly>[];
  for (var d = period.start; !d.isAfter(period.end); d = addDays(d, 1)) {
    if (!hasData.contains(d)) continue;
    final base = [
      for (var w = 1; w <= 8; w++)
        if (hasData.contains(addDays(d, -7 * w))) history[addDays(d, -7 * w)]!,
    ];
    if (base.length < 4) continue;
    final mean = base.reduce((a, b) => a + b) / base.length;
    final deviation = math.sqrt(
      base.fold<double>(0, (s, v) => s + (v - mean) * (v - mean)) / base.length,
    );
    final distance = (history[d]! - mean).abs();
    if (mean > 0 && distance > 3 * deviation && distance > mean * 0.2) {
      result.add(Anomaly(metric, Point(d, history[d]!), mean));
    }
  }
  return result;
}

class Driver {
  const Driver(this.label, this.before, this.after);

  final String label;
  final double before;
  final double after;

  double get delta => after - before;
}

/// How much each channel moved an additive metric, biggest move first.
List<Driver> drivers(
  List<DailyStat> stats,
  Metric metric,
  Period now,
  Period before,
) {
  assert(metric.isAdditive, 'Ratios cannot be split into parts');
  return [
    for (final c in Channel.values)
      Driver(
        c.label,
        total(inPeriod(stats, before, channel: c), metric),
        total(inPeriod(stats, now, channel: c), metric),
      ),
  ]..sort((a, b) => b.delta.abs().compareTo(a.delta.abs()));
}

/// Average per weekday, Monday first.
List<double> weekdayPattern(List<Point> daily) => [
  for (var day = 1; day <= 7; day++)
    () {
      final values = daily.where((p) => p.date.weekday == day);
      return values.isEmpty
          ? 0.0
          : values.fold<double>(0, (s, p) => s + p.value) / values.length;
    }(),
];

/// Expected values after [last], from the mean of the same weekday in the four
/// weeks before it.
List<Point> forecast(
  List<DailyStat> stats,
  Metric metric,
  DateTime last,
  int days,
) {
  final pattern = weekdayPattern(
    series(stats, metric, Period.lastDays(28, last)),
  );
  return [
    for (var i = 1; i <= days; i++)
      () {
        final date = addDays(last, i);
        return Point(date, pattern[date.weekday - 1]);
      }(),
  ];
}

class FunnelStep {
  const FunnelStep(this.label, this.count, this.ofPrevious, this.ofFirst);

  final String label;
  final int count;
  final double ofPrevious;
  final double ofFirst;
}

List<FunnelStep> funnel(List<DailyStat> stats) {
  int sum(int Function(DailyStat s) of) =>
      stats.fold(0, (total, s) => total + of(s));
  final counts = [
    ('Visited', sum((s) => s.visitors)),
    ('Viewed a product', sum((s) => s.productViews)),
    ('Added to cart', sum((s) => s.carts)),
    ('Started checkout', sum((s) => s.checkouts)),
    ('Ordered', sum((s) => s.orders)),
  ];
  double share(int a, int b) => b == 0 ? 0 : a / b;
  return [
    for (final (i, (label, count)) in counts.indexed)
      FunnelStep(
        label,
        count,
        i == 0 ? 1 : share(count, counts[i - 1].$2),
        share(count, counts.first.$2),
      ),
  ];
}

/// The step after which the most people leave.
FunnelStep biggestLeak(List<FunnelStep> steps) =>
    steps.skip(1).reduce((a, b) => b.ofPrevious < a.ofPrevious ? b : a);

/// Customers who first ordered in [month] and the share still ordering later.
class Cohort extends Entity {
  const Cohort({
    required this.id,
    required this.month,
    required this.size,
    required this.active,
  });

  @override
  final String id;
  final DateTime month;
  final int size;

  /// Active customers per month, starting with the first.
  final List<int> active;

  double retention(int monthsLater) =>
      size == 0 ? 0 : active[monthsLater] / size;

  @override
  List<Object?> get props => [id, month, size, active];
}

/// Retention [monthsLater] over every cohort old enough, weighted by size.
double? averageRetention(List<Cohort> cohorts, int monthsLater) {
  final old = cohorts.where((c) => c.active.length > monthsLater);
  final size = old.fold(0, (s, c) => s + c.size);
  return size == 0
      ? null
      : old.fold(0, (s, c) => s + c.active[monthsLater]) / size;
}
