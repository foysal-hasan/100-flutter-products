import 'package:calendo/core/core.dart' show DateOnly;

import 'event.dart';
import 'recurrence.dart';

/// Expands [events] into the occurrences that touch `[from, to)`, by start.
List<CalendarEvent> occurrencesBetween(
  Iterable<CalendarEvent> events,
  DateTime from,
  DateTime to,
) {
  final result = <CalendarEvent>[];
  for (final event in events) {
    final skipped = event.excluded.map((d) => d.dateOnly).toSet();
    for (final start in event.recurrence.starts(event.start)) {
      if (!start.isBefore(to)) break;
      if (skipped.contains(start.dateOnly)) continue;
      final occurrence = event.at(start);
      if (occurrence.end.isAfter(from) || !start.isBefore(from)) {
        result.add(occurrence);
      }
    }
  }
  return result..sort(_byStart);
}

int _byStart(CalendarEvent a, CalendarEvent b) {
  final byStart = a.start.compareTo(b.start);
  return byStart != 0 ? byStart : b.duration.compareTo(a.duration);
}

/// How far an edit or deletion of a repeating event reaches.
enum EditScope {
  one('This event only'),
  future('This and future events'),
  all('All events in the series');

  const EditScope(this.label);

  final String label;
}

/// A reversible set of writes. Records only in [after] are created, records
/// only in [before] are deleted, and records in both are updated.
class EventChange {
  const EventChange({this.before = const [], this.after = const []});

  final List<CalendarEvent> before;
  final List<CalendarEvent> after;

  EventChange get inverse => EventChange(before: after, after: before);

  Iterable<CalendarEvent> get created =>
      after.where((e) => before.every((b) => b.id != e.id));
  Iterable<CalendarEvent> get deleted =>
      before.where((e) => after.every((a) => a.id != e.id));
  Iterable<CalendarEvent> get updated =>
      after.where((e) => before.any((b) => b.id == e.id));
}

/// Applies [edited], a modified copy of the occurrence starting at
/// [occurrence], to [series]. [newId] names the event split off the series.
EventChange editOccurrence({
  required CalendarEvent series,
  required DateTime occurrence,
  required CalendarEvent edited,
  required EditScope scope,
  required String newId,
}) {
  final isFirst = occurrence.isSameDay(_firstStart(series));
  if (!series.recurrence.repeats ||
      scope == EditScope.all ||
      (scope == EditScope.future && isFirst)) {
    final shift = daysBetween(occurrence, edited.start);
    final base = series.recurrence.repeats ? series.start : edited.start;
    final moved = edited.at(
      DateTime(
        base.year,
        base.month,
        base.day + (series.recurrence.repeats ? shift : 0),
        edited.start.hour,
        edited.start.minute,
      ),
    );
    return EventChange(
      before: [series],
      after: [
        moved.copyWith(
          excluded: [
            for (final day in series.excluded)
              DateTime(day.year, day.month, day.day + shift),
          ],
        ),
      ],
    );
  }
  if (scope == EditScope.one) {
    return EventChange(
      before: [series],
      after: [
        ..._without(series, occurrence),
        edited.copyWith(
          id: newId,
          recurrence: Recurrence.never,
          excluded: const [],
        ),
      ],
    );
  }
  var rule = edited.recurrence;
  if (rule == series.recurrence && rule.count != null) {
    final used = series.recurrence
        .starts(series.start)
        .takeWhile((s) => s.dateOnly.isBefore(occurrence.dateOnly))
        .length;
    rule = rule.withCount(rule.count! - used);
  }
  return EventChange(
    before: [series],
    after: [
      _endBefore(series, occurrence),
      edited.copyWith(
        id: newId,
        recurrence: rule,
        excluded: [
          for (final day in series.excluded)
            if (day.isAfter(occurrence)) day,
        ],
      ),
    ],
  );
}

EventChange deleteOccurrence({
  required CalendarEvent series,
  required DateTime occurrence,
  required EditScope scope,
}) => EventChange(
  before: [series],
  after: switch (scope) {
    EditScope.all => const [],
    _ when !series.recurrence.repeats => const [],
    EditScope.future =>
      occurrence.isSameDay(_firstStart(series))
          ? const []
          : [_endBefore(series, occurrence)],
    EditScope.one => _without(series, occurrence),
  },
);

DateTime _firstStart(CalendarEvent series) =>
    series.recurrence.starts(series.start).first;

CalendarEvent _endBefore(CalendarEvent series, DateTime occurrence) =>
    series.copyWith(
      recurrence: series.recurrence.endingOn(
        DateTime(occurrence.year, occurrence.month, occurrence.day - 1),
      ),
    );

/// The series without [occurrence], or nothing once every day is excluded.
List<CalendarEvent> _without(CalendarEvent series, DateTime occurrence) {
  final next = series.copyWith(
    excluded: [...series.excluded, occurrence.dateOnly],
  );
  final skipped = next.excluded.map((d) => d.dateOnly).toSet();
  final exhausted =
      next.recurrence.isFinite &&
      next.recurrence
          .starts(next.start)
          .every((s) => skipped.contains(s.dateOnly));
  return [if (!exhausted) next];
}
