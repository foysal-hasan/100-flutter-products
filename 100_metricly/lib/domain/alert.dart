import 'package:metricly/core/core.dart';

import 'metric.dart';
import 'period.dart';

enum Condition {
  below('falls below'),
  above('rises above'),
  drops('drops more than'),
  jumps('jumps more than');

  const Condition(this.label);

  final String label;

  /// Compares with the same weekday a week earlier.
  bool get isRelative => this == drops || this == jumps;
}

/// Watches a daily value.
class AlertRule extends Entity {
  const AlertRule({
    required this.id,
    required this.metric,
    required this.condition,
    required this.threshold,
    this.channel,
    this.isOn = true,
  });

  @override
  final String id;
  final Metric metric;
  final Condition condition;

  /// Metric unit, or a share such as 0.2 for relative conditions.
  final double threshold;
  final Channel? channel;
  final bool isOn;

  String get summary =>
      '${channel == null ? '' : '${channel!.label} '}'
      '${channel == null ? metric.label : metric.label.toLowerCase()} '
      '${condition.label} '
      '${condition.isRelative ? '${Fmt.percent(threshold)} in a week' : metric.format(threshold)}';

  AlertRule copyWith({bool? isOn}) => AlertRule(
    id: id,
    metric: metric,
    condition: condition,
    threshold: threshold,
    channel: channel,
    isOn: isOn ?? this.isOn,
  );

  /// Days in [period] on which the rule fires. Days without data never do.
  List<AlertHit> hits(List<DailyStat> stats, Period period) {
    final mine = channel == null
        ? stats
        : stats.where((s) => s.channel == channel).toList();
    final hasData = {for (final s in mine) s.date};
    final values = {
      for (final p in series(
        mine,
        metric,
        Period(addDays(period.start, -7), period.end),
      ))
        p.date: p.value,
    };
    final result = <AlertHit>[];
    for (var d = period.start; !d.isAfter(period.end); d = addDays(d, 1)) {
      if (!hasData.contains(d)) continue;
      final value = values[d]!;
      final before = hasData.contains(addDays(d, -7))
          ? values[addDays(d, -7)]
          : null;
      final delta = before == null ? null : change(value, before);
      final fires = switch (condition) {
        Condition.below => value < threshold,
        Condition.above => value > threshold,
        Condition.drops => delta != null && delta < -threshold,
        Condition.jumps => delta != null && delta > threshold,
      };
      if (fires) result.add(AlertHit(this, d, value, delta));
    }
    return result;
  }

  @override
  List<Object?> get props => [id, metric, condition, threshold, channel, isOn];
}

class AlertHit extends Equatable {
  const AlertHit(this.rule, this.date, this.value, this.delta);

  final AlertRule rule;
  final DateTime date;
  final double value;
  final double? delta;

  String get id => '${rule.id}-${date.toIso8601String()}';

  @override
  List<Object?> get props => [rule.id, date];
}
