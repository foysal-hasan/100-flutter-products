import 'package:helpdesk/core/core.dart';

import 'people.dart';
import 'sla.dart';
import 'ticket.dart';

/// Support performance over the last [days] days.
class Report {
  Report(List<Ticket> all, this.policies, this.now, {this.days = 7})
    : start = DateTime(now.year, now.month, now.day - days + 1),
      _all = all.where((t) => !t.isMerged).toList();

  final List<Ticket> _all;
  final List<SlaPolicy> policies;
  final DateTime now;
  final int days;
  final DateTime start;

  late final List<Ticket> created = _all
      .where((t) => !t.createdAt.isBefore(start))
      .toList();

  late final List<Ticket> solved = _all
      .where((t) => t.solvedAt != null && !t.solvedAt!.isBefore(start))
      .toList();

  SlaStatus sla(Ticket t) =>
      SlaStatus(t, SlaPolicy.of(t.priority, policies), now);

  /// Share of solved tickets inside target; null when none were solved.
  double? compliance([Priority? priority]) {
    final set = solved
        .where((t) => priority == null || t.priority == priority)
        .toList();
    if (set.isEmpty) return null;
    return set.where((t) => sla(t).state == SlaState.met).length / set.length;
  }

  double? get satisfaction => _mean([
    for (final t in solved)
      if (t.rating != null) t.rating!.toDouble(),
  ]);

  Duration? get medianFirstReply => _median([
    for (final t in created)
      if (t.firstReplyAt != null) t.firstReplyAt!.difference(t.createdAt),
  ]);

  Duration? get medianResolution =>
      _median([for (final t in solved) t.solvedAt!.difference(t.createdAt)]);

  /// `(day, created, solved)` for every day of the period.
  List<(DateTime, int, int)> get volume => [
    for (var i = 0; i < days; i++)
      () {
        final day = DateTime(start.year, start.month, start.day + i);
        return (
          day,
          created.where((t) => t.createdAt.isSameDay(day)).length,
          solved.where((t) => t.solvedAt!.isSameDay(day)).length,
        );
      }(),
  ];

  Map<Topic, int> get byTopic => {
    for (final topic in Topic.values)
      topic: created.where((t) => t.topic == topic).length,
  };

  int solvedBy(String agentId) =>
      solved.where((t) => t.assigneeId == agentId).length;

  double? satisfactionOf(String agentId) => _mean([
    for (final t in solved)
      if (t.assigneeId == agentId && t.rating != null) t.rating!.toDouble(),
  ]);

  static double? _mean(List<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

  static Duration? _median(List<Duration> values) {
    if (values.isEmpty) return null;
    final sorted = [...values]..sort();
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[middle]
        : (sorted[middle - 1] + sorted[middle]) ~/ 2;
  }
}

/// Spreadsheet-ready ticket list. Cells are quoted, and formula prefixes are
/// neutralised because subjects come from customers.
String ticketsToCsv(
  List<Ticket> tickets,
  String Function(String customerId) customer,
  String Function(String agentId) agent,
) {
  String cell(Object? value) {
    var text = '${value ?? ''}';
    if (text.startsWith(RegExp('[=+@-]'))) text = "'$text";
    return '"${text.replaceAll('"', '""')}"';
  }

  return [
    [
      'Number',
      'Subject',
      'Customer',
      'Topic',
      'Priority',
      'Status',
      'Agent',
    ].followedBy(['Created', 'Solved', 'Rating']).map(cell).join(','),
    for (final t in tickets)
      [
        t.id,
        t.subject,
        customer(t.customerId),
        t.topic.label,
        t.priority.label,
        t.status.label,
        t.isUnassigned ? '' : agent(t.assigneeId),
        t.createdAt.toIso8601String(),
        t.solvedAt?.toIso8601String(),
        t.rating,
      ].map(cell).join(','),
  ].join('\r\n');
}

/// `3h 20m`, `2d 4h` or `45m`.
String spanLabel(Duration d) {
  final v = d.abs();
  if (v.inHours >= 48) return '${v.inDays}d ${v.inHours % 24}h';
  if (v.inHours > 0) return '${v.inHours}h ${v.inMinutes % 60}m';
  return '${v.inMinutes}m';
}
