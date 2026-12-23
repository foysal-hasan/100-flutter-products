import 'package:metricly/core/core.dart';

import 'metric.dart';

DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// Whole days between two dates, safe across clock changes.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Inclusive date range.
class Period extends Equatable {
  const Period(this.start, this.end);

  factory Period.lastDays(int days, DateTime end) =>
      Period(addDays(end, 1 - days), end.dateOnly);

  final DateTime start;
  final DateTime end;

  int get days => daysBetween(start, end) + 1;

  /// Same number of days directly before.
  Period get previous => Period(addDays(start, -days), addDays(start, -1));

  /// 52 weeks earlier, so weekdays line up.
  Period get lastYear => Period(addDays(start, -364), addDays(end, -364));

  bool contains(DateTime d) => !d.isBefore(start) && !d.isAfter(end);

  String get label => start.year == end.year
      ? '${Fmt.dayMonth(start)} to ${Fmt.date(end)}'
      : '${Fmt.date(start)} to ${Fmt.date(end)}';

  @override
  List<Object?> get props => [start, end];
}

enum Compare {
  previous('Previous period'),
  lastYear('A year earlier'),
  none('No comparison');

  const Compare(this.label);

  final String label;

  Period? of(Period p) => switch (this) {
    previous => p.previous,
    lastYear => p.lastYear,
    none => null,
  };
}

enum Grain {
  day('Daily'),
  week('Weekly'),
  month('Monthly');

  const Grain(this.label);

  final String label;

  DateTime startOf(DateTime d, {required bool mondayFirst}) => switch (this) {
    day => d.dateOnly,
    week => addDays(d, -(mondayFirst ? d.weekday - 1 : d.weekday % 7)),
    month => DateTime(d.year, d.month),
  };

  DateTime next(DateTime d) => switch (this) {
    day => addDays(d, 1),
    week => addDays(d, 7),
    month => DateTime(d.year, d.month + 1),
  };
}

class Point extends Equatable {
  const Point(this.date, this.value);

  final DateTime date;
  final double value;

  @override
  List<Object?> get props => [date, value];
}

List<DailyStat> inPeriod(
  List<DailyStat> stats,
  Period period, {
  Channel? channel,
  Device? device,
}) => stats
    .where(
      (s) =>
          period.contains(s.date) &&
          (channel == null || s.channel == channel) &&
          (device == null || s.device == device),
    )
    .toList();

/// One value per bucket, oldest first. Buckets without data count as 0. A
/// bucket is dated by its first day inside [period]. With [wholeOnly], weeks and
/// months that [period] cuts off are left out, unless fewer than two remain.
List<Point> series(
  List<DailyStat> stats,
  Metric metric,
  Period period, {
  Grain grain = Grain.day,
  bool mondayFirst = true,
  bool wholeOnly = false,
}) {
  final buckets = <DateTime, List<DailyStat>>{};
  for (
    var d = grain.startOf(period.start, mondayFirst: mondayFirst);
    !d.isAfter(period.end);
    d = grain.next(d)
  ) {
    buckets[d] = [];
  }
  for (final s in stats) {
    if (!period.contains(s.date)) continue;
    buckets[grain.startOf(s.date, mondayFirst: mondayFirst)]?.add(s);
  }
  if (wholeOnly) {
    bool isWhole(DateTime d) =>
        !d.isBefore(period.start) &&
        !addDays(grain.next(d), -1).isAfter(period.end);
    if (buckets.keys.where(isWhole).length >= 2) {
      buckets.removeWhere((d, _) => !isWhole(d));
    }
  }
  return [
    for (final MapEntry(:key, :value) in buckets.entries)
      Point(
        key.isBefore(period.start) ? period.start : key,
        total(value, metric),
      ),
  ];
}
