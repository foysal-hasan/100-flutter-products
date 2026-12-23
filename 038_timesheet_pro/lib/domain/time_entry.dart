import 'package:timesheet_pro/core/core.dart' show DateOnly, Entity, Equatable;

import 'project.dart';

class TimeEntry extends Entity {
  const TimeEntry({
    required this.id,
    required this.projectId,
    required this.start,
    required this.duration,
    this.task = '',
    this.note = '',
    this.billable = true,
    this.invoiceId = '',
  });

  @override
  final String id;
  final String projectId;
  final DateTime start;
  final Duration duration;
  final String task;
  final String note;

  /// Whether the time may be charged. Projects without a rate earn nothing
  /// either way.
  final bool billable;

  /// Invoice that charges this time. Empty while unbilled.
  final String invoiceId;

  DateTime get end => start.add(duration);
  bool get isInvoiced => invoiceId.isNotEmpty;

  bool overlaps(TimeEntry other) =>
      id != other.id && start.isBefore(other.end) && other.start.isBefore(end);

  TimeEntry copyWith({
    String? id,
    DateTime? start,
    Duration? duration,
    String? invoiceId,
  }) => TimeEntry(
    id: id ?? this.id,
    projectId: projectId,
    start: start ?? this.start,
    duration: duration ?? this.duration,
    task: task,
    note: note,
    billable: billable,
    invoiceId: invoiceId ?? this.invoiceId,
  );

  @override
  List<Object?> get props => [
    id,
    projectId,
    start,
    duration,
    task,
    note,
    billable,
    invoiceId,
  ];
}

class RunningTimer extends Equatable {
  const RunningTimer({
    required this.projectId,
    required this.startedAt,
    this.task = '',
    this.note = '',
  });

  final String projectId;
  final DateTime startedAt;
  final String task;
  final String note;

  @override
  List<Object?> get props => [projectId, startedAt, task, note];

  /// Entries to log when the timer stops at [end]. Work past midnight is split
  /// so that each day gets its own share. A started second counts.
  List<TimeEntry> finish(DateTime end, String Function() newId) {
    final entries = <TimeEntry>[];
    var from = startedAt;
    while (from.isBefore(end)) {
      final midnight = DateTime(from.year, from.month, from.day + 1);
      final to = end.isBefore(midnight) ? end : midnight;
      final micros = to.difference(from).inMicroseconds;
      entries.add(
        TimeEntry(
          id: newId(),
          projectId: projectId,
          start: from,
          duration: Duration(seconds: (micros / 1e6).ceil()),
          task: task,
          note: note,
        ),
      );
      from = to;
    }
    return entries;
  }
}

/// Rounds billable time up to a unit agreed with clients.
enum Rounding {
  none('Exact', 0),
  five('Up to 5 min', 5),
  six('Up to 6 min', 6),
  fifteen('Up to 15 min', 15),
  thirty('Up to 30 min', 30);

  const Rounding(this.label, this.minutes);

  final String label;
  final int minutes;

  Duration apply(Duration duration) {
    if (minutes == 0) return duration;
    final unit = minutes * 60;
    return Duration(seconds: (duration.inSeconds + unit - 1) ~/ unit * unit);
  }
}

Duration totalTime(Iterable<TimeEntry> entries) =>
    entries.fold(Duration.zero, (sum, e) => sum + e.duration);

/// Charge for [duration] at [rateCents] per hour, to the nearest cent.
int chargeCents(Duration duration, int rateCents) =>
    (duration.inSeconds * rateCents / 3600).round();

/// Value of the billable [entries]. Each entry is rounded on its own.
int earningsCents(
  Iterable<TimeEntry> entries,
  Iterable<Project> projects, {
  Rounding rounding = Rounding.none,
}) {
  final rates = {for (final p in projects) p.id: p.rateCents};
  return entries
      .where((e) => e.billable)
      .fold(
        0,
        (sum, e) =>
            sum +
            chargeCents(rounding.apply(e.duration), rates[e.projectId] ?? 0),
      );
}

/// Entries of [day], earliest first.
List<TimeEntry> entriesOn(DateTime day, Iterable<TimeEntry> entries) =>
    entries.where((e) => e.start.isSameDay(day)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));

/// Start for a new entry on [day]: the end of the last one, or [workStart].
DateTime nextFreeStart(
  DateTime day,
  Iterable<TimeEntry> entries, {
  int workStart = 9,
}) {
  final last = entriesOn(day, entries).lastOrNull;
  final fallback = DateTime(day.year, day.month, day.day, workStart);
  return last == null || !last.end.isSameDay(day) ? fallback : last.end;
}

String formatHours(Duration d) =>
    '${d.inHours}h ${(d.inMinutes % 60).toString().padLeft(2, '0')}m';
