import 'package:metricly/core/core.dart';

import 'insight.dart';
import 'metric.dart';
import 'period.dart';

/// A question asked of the data: metric, range, filters and split.
class Query extends Equatable {
  const Query({
    this.metric = Metric.revenue,
    this.days = 30,
    this.custom,
    this.channel,
    this.device,
    this.byChannel = false,
    this.grain = Grain.day,
    this.compare = Compare.previous,
  });

  final Metric metric;

  /// Trailing days, unless [custom] is set.
  final int days;
  final Period? custom;
  final Channel? channel;
  final Device? device;

  /// Draws one line per channel instead of the total.
  final bool byChannel;
  final Grain grain;
  final Compare compare;

  Period period(DateTime last) => custom ?? Period.lastDays(days, last);

  String get summary => [
    metric.label,
    if (custom == null) 'last $days days' else custom!.label,
    if (channel != null) channel!.label,
    if (device != null) device!.label,
    if (byChannel && channel == null) 'by channel',
  ].join(' · ');

  Query copyWith({
    Metric? metric,
    int? days,
    Period? Function()? custom,
    Channel? Function()? channel,
    Device? Function()? device,
    bool? byChannel,
    Grain? grain,
    Compare? compare,
  }) => Query(
    metric: metric ?? this.metric,
    days: days ?? this.days,
    custom: custom == null ? this.custom : custom(),
    channel: channel == null ? this.channel : channel(),
    device: device == null ? this.device : device(),
    byChannel: byChannel ?? this.byChannel,
    grain: grain ?? this.grain,
    compare: compare ?? this.compare,
  );

  @override
  List<Object?> get props => [
    metric,
    days,
    custom,
    channel,
    device,
    byChannel,
    grain,
    compare,
  ];
}

class SavedReport extends Entity {
  const SavedReport({
    required this.id,
    required this.name,
    required this.query,
    required this.owner,
    this.note = '',
    this.pinned = false,
  });

  @override
  final String id;
  final String name;
  final Query query;
  final String owner;
  final String note;

  /// Shown on the overview.
  final bool pinned;

  SavedReport copyWith({
    String? id,
    String? name,
    Query? query,
    String? owner,
    String? note,
    bool? pinned,
  }) => SavedReport(
    id: id ?? this.id,
    name: name ?? this.name,
    query: query ?? this.query,
    owner: owner ?? this.owner,
    note: note ?? this.note,
    pinned: pinned ?? this.pinned,
  );

  @override
  List<Object?> get props => [id, name, query, owner, note, pinned];
}

/// Something that happened and may explain the numbers.
class Annotation extends Entity {
  const Annotation({
    required this.id,
    required this.date,
    required this.text,
    required this.author,
  });

  @override
  final String id;
  final DateTime date;
  final String text;
  final String author;

  @override
  List<Object?> get props => [id, date, text, author];
}

enum GoalSpan {
  month('This month'),
  quarter('This quarter');

  const GoalSpan(this.label);

  final String label;

  Period of(DateTime day) {
    final first = this == month
        ? DateTime(day.year, day.month)
        : DateTime(day.year, (day.month - 1) ~/ 3 * 3 + 1);
    return Period(
      first,
      DateTime(first.year, first.month + (this == month ? 1 : 3), 0),
    );
  }
}

enum GoalState {
  reached('Reached', Color(0xFF15803D)),
  onTrack('On track', Color(0xFF15803D)),
  atRisk('At risk', Color(0xFFB45309)),
  behind('Behind', Color(0xFFDC2626));

  const GoalState(this.label, this.color);

  final String label;
  final Color color;
}

/// A target for an additive metric in the running month or quarter.
class Goal extends Entity {
  const Goal({
    required this.id,
    required this.metric,
    required this.target,
    this.span = GoalSpan.month,
    this.channel,
  });

  @override
  final String id;
  final Metric metric;

  /// In the metric's unit; cents for money.
  final double target;
  final GoalSpan span;
  final Channel? channel;

  static const metrics = [
    Metric.revenue,
    Metric.orders,
    Metric.visitors,
    Metric.newCustomers,
  ];

  GoalProgress progress(List<DailyStat> stats, DateTime last) {
    final period = span.of(last);
    final mine = channel == null
        ? stats
        : stats.where((s) => s.channel == channel).toList();
    final value = total(inPeriod(mine, period), metric);
    final left = daysBetween(last, period.end);
    final ahead = forecast(
      mine,
      metric,
      last,
      left,
    ).fold<double>(0, (sum, p) => sum + p.value);
    return GoalProgress(
      period: period,
      value: value,
      projected: value + ahead,
      target: target,
      daysLeft: left,
    );
  }

  @override
  List<Object?> get props => [id, metric, target, span, channel];
}

class GoalProgress {
  const GoalProgress({
    required this.period,
    required this.value,
    required this.projected,
    required this.target,
    required this.daysLeft,
  });

  final Period period;
  final double value;

  /// Value at the end of the period if sales follow the last four weeks.
  final double projected;
  final double target;
  final int daysLeft;

  double get share => target == 0 ? 0 : value / target;

  /// Needed per remaining day to reach the target.
  double get neededPerDay =>
      daysLeft == 0 || value >= target ? 0 : (target - value) / daysLeft;

  GoalState get state => value >= target
      ? GoalState.reached
      : projected >= target
      ? GoalState.onTrack
      : projected >= target * 0.92
      ? GoalState.atRisk
      : GoalState.behind;
}
