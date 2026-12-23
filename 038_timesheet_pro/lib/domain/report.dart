import 'project.dart';
import 'time_entry.dart';
import 'week.dart';

enum ReportPeriod {
  week('Week'),
  month('Month'),
  quarter('Quarter');

  const ReportPeriod(this.label);

  final String label;

  /// Start and exclusive end of the period [offset] periods from [now].
  (DateTime, DateTime) range(
    DateTime now,
    int offset, {
    int firstDay = DateTime.monday,
  }) {
    switch (this) {
      case ReportPeriod.week:
        final start = addDays(weekStart(now, firstDay: firstDay), offset * 7);
        return (start, addDays(start, 7));
      case ReportPeriod.month:
        return (
          DateTime(now.year, now.month + offset),
          DateTime(now.year, now.month + offset + 1),
        );
      case ReportPeriod.quarter:
        final month = (now.month - 1) ~/ 3 * 3 + 1 + offset * 3;
        return (DateTime(now.year, month), DateTime(now.year, month + 3));
    }
  }
}

enum ReportGroup {
  project('Project'),
  client('Client'),
  task('Task');

  const ReportGroup(this.label);

  final String label;
}

class ReportRow {
  const ReportRow({
    required this.id,
    required this.label,
    required this.color,
    required this.time,
    required this.cents,
  });

  /// Project or client id, or the task name.
  final String id;
  final String label;
  final int color;
  final Duration time;
  final int cents;
}

/// Totals of [entries] per [group], longest first.
List<ReportRow> reportRows(
  Iterable<TimeEntry> entries, {
  required ReportGroup group,
  required List<Project> projects,
  required List<Client> clients,
  Rounding rounding = Rounding.none,
}) {
  final byId = {for (final p in projects) p.id: p};
  final names = {for (final c in clients) c.id: c.name};
  final groups = <String, List<TimeEntry>>{};
  for (final e in entries) {
    final key = switch (group) {
      ReportGroup.project => e.projectId,
      ReportGroup.client => byId[e.projectId]?.clientId ?? '',
      ReportGroup.task => e.task,
    };
    groups.putIfAbsent(key, () => []).add(e);
  }
  return [
    for (final MapEntry(key: id, value: own) in groups.entries)
      ReportRow(
        id: id,
        label: switch (group) {
          ReportGroup.project => byId[id]?.name ?? 'Removed project',
          ReportGroup.client => names[id] ?? 'No client',
          ReportGroup.task => id.isEmpty ? 'No task' : id,
        },
        color: byId[own.first.projectId]?.color ?? 0xFF64748B,
        time: totalTime(own),
        cents: earningsCents(own, projects, rounding: rounding),
      ),
  ]..sort((a, b) => b.time.compareTo(a.time));
}

/// Share of tracked time that can be charged, from 0 to 1.
double billableShare(Iterable<TimeEntry> entries, List<Project> projects) {
  final rated = {
    for (final p in projects)
      if (p.isBillable) p.id,
  };
  final total = totalTime(entries).inSeconds;
  if (total == 0) return 0;
  return totalTime(
        entries.where((e) => e.billable && rated.contains(e.projectId)),
      ).inSeconds /
      total;
}

/// Spreadsheet rows with quoted text fields, one per entry.
String toCsv(
  Iterable<TimeEntry> entries,
  List<Project> projects,
  List<Client> clients,
) {
  final byId = {for (final p in projects) p.id: p};
  final names = {for (final c in clients) c.id: c.name};
  String quote(String s) => '"${s.replaceAll('"', '""')}"';
  return [
    'Date,Start,End,Hours,Client,Project,Task,Note,Billable,Amount',
    for (final e
        in entries.toList()..sort((a, b) => a.start.compareTo(b.start)))
      [
        weekId(e.start),
        e.start.toIso8601String().substring(11, 16),
        e.end.toIso8601String().substring(11, 16),
        (e.duration.inSeconds / 3600).toStringAsFixed(2),
        quote(names[byId[e.projectId]?.clientId] ?? ''),
        quote(byId[e.projectId]?.name ?? ''),
        quote(e.task),
        quote(e.note),
        e.billable ? 'yes' : 'no',
        (earningsCents([e], projects) / 100).toStringAsFixed(2),
      ].join(','),
  ].join('\n');
}
