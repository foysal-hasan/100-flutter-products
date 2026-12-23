import 'package:timesheet_pro/core/core.dart' show DateOnly, Entity;

import 'time_entry.dart';

/// A week the user has handed in. The id is its first day, `2026-05-04`.
class WeekSubmission extends Entity {
  const WeekSubmission({required this.id, required this.submittedAt});

  @override
  final String id;
  final DateTime submittedAt;

  @override
  List<Object?> get props => [id, submittedAt];
}

/// First day of the week containing [day]. [firstDay] is an ISO weekday.
DateTime weekStart(DateTime day, {int firstDay = DateTime.monday}) =>
    DateTime(day.year, day.month, day.day - (day.weekday - firstDay) % 7);

DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

String weekId(DateTime start) => start.toIso8601String().substring(0, 10);

List<TimeEntry> entriesBetween(
  Iterable<TimeEntry> entries,
  DateTime from,
  DateTime to,
) => entries
    .where((e) => !e.start.isBefore(from) && e.start.isBefore(to))
    .toList();

List<TimeEntry> entriesInWeek(Iterable<TimeEntry> entries, DateTime start) =>
    entriesBetween(entries, start, addDays(start, 7));

/// Hours for each of the seven days from [start].
List<double> hoursByDay(Iterable<TimeEntry> entries, DateTime start) => [
  for (var i = 0; i < 7; i++)
    totalTime(entriesOn(addDays(start, i), entries)).inMinutes / 60,
];

/// Why [entry] cannot be changed, or null. Invoiced time is locked for good;
/// a submitted week can be reopened.
String? lockReason(TimeEntry entry, Iterable<WeekSubmission> submissions) =>
    entry.isInvoiced
    ? 'This time is on an invoice'
    : isSubmitted(entry.start, submissions)
    ? 'This week is submitted'
    : null;

/// Holds for either week-start preference, because the submission stores the
/// day its week began.
bool isSubmitted(DateTime day, Iterable<WeekSubmission> submissions) =>
    submissions.any((s) {
      final start = DateTime.parse(s.id);
      return !day.isBefore(start) && day.isBefore(addDays(start, 7));
    });

/// One row of the weekly grid.
class WeekRow {
  const WeekRow(this.projectId, this.days);

  final String projectId;

  /// Seven daily totals.
  final List<Duration> days;

  Duration get total => days.fold(Duration.zero, (sum, d) => sum + d);
}

/// Projects with time in the week, busiest first, followed by [pinned]
/// projects without any.
List<WeekRow> weekGrid(
  Iterable<TimeEntry> entries,
  DateTime start, {
  Iterable<String> pinned = const [],
}) {
  final week = entriesInWeek(entries, start);
  final ids = {for (final e in week) e.projectId};
  final rows = [
    for (final id in ids)
      WeekRow(id, [
        for (var i = 0; i < 7; i++)
          totalTime(
            week.where(
              (e) => e.projectId == id && e.start.isSameDay(addDays(start, i)),
            ),
          ),
      ]),
  ]..sort((a, b) => b.total.compareTo(a.total));
  return [
    ...rows,
    for (final id in pinned)
      if (!ids.contains(id)) WeekRow(id, List.filled(7, Duration.zero)),
  ];
}
