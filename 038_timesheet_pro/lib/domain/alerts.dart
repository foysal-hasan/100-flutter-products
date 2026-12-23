import 'package:timesheet_pro/core/core.dart' show Equatable;

import 'invoice.dart';
import 'project.dart';
import 'time_entry.dart';
import 'week.dart';

enum AlertKind { longTimer, overdue, budget, overlap, unsubmitted, longEntry }

class WorkAlert extends Equatable {
  const WorkAlert(
    this.kind, {
    this.project,
    this.entry,
    this.other,
    this.invoice,
    this.week,
    this.ratio = 0,
  });

  final AlertKind kind;
  final Project? project;
  final TimeEntry? entry;
  final TimeEntry? other;
  final Invoice? invoice;

  /// First day of an unsubmitted week.
  final DateTime? week;

  /// Used share of a project budget.
  final double ratio;

  @override
  List<Object?> get props => [
    kind,
    project,
    entry,
    other,
    invoice,
    week,
    ratio,
  ];
}

const _longTimer = Duration(hours: 8);
const _longEntry = Duration(hours: 10);

/// Share of the budget that [entries] of [project] use, or null without one.
double? budgetUse(Project project, Iterable<TimeEntry> entries) {
  final budget = project.budgetHours;
  if (budget == null || budget == 0) return null;
  return totalTime(entries.where((e) => e.projectId == project.id)).inMinutes /
      (budget * 60);
}

/// Everything that needs attention, most urgent kind first. Overlaps and long
/// entries are only reported while they can still be corrected.
List<WorkAlert> buildAlerts({
  required DateTime now,
  required List<TimeEntry> entries,
  required List<Project> projects,
  required List<Invoice> invoices,
  required List<WeekSubmission> submissions,
  RunningTimer? timer,
  int firstDay = DateTime.monday,
}) {
  final open = entries.where((e) => lockReason(e, submissions) == null).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  final overlaps = <WorkAlert>[];
  for (var i = 0; i < open.length; i++) {
    for (var j = i + 1; j < open.length; j++) {
      if (!open[j].start.isBefore(open[i].end)) break;
      overlaps.add(
        WorkAlert(AlertKind.overlap, entry: open[i], other: open[j]),
      );
    }
  }
  final lastWeek = addDays(weekStart(now, firstDay: firstDay), -7);
  final needsSubmit =
      entriesInWeek(entries, lastWeek).isNotEmpty &&
      !isSubmitted(lastWeek, submissions);
  return [
    if (timer != null && now.difference(timer.startedAt) >= _longTimer)
      const WorkAlert(AlertKind.longTimer),
    for (final i in invoices)
      if (i.status(now) == InvoiceStatus.overdue)
        WorkAlert(AlertKind.overdue, invoice: i),
    for (final p in projects.where((p) => !p.archived))
      if (budgetUse(p, entries) case final use? when use >= 0.8)
        WorkAlert(AlertKind.budget, project: p, ratio: use),
    ...overlaps,
    if (needsSubmit) WorkAlert(AlertKind.unsubmitted, week: lastWeek),
    for (final e in open)
      if (e.duration >= _longEntry) WorkAlert(AlertKind.longEntry, entry: e),
  ];
}
