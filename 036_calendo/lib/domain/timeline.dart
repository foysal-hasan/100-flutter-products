import 'package:calendo/core/core.dart' show DateOnly;

import 'event.dart';
import 'series.dart';

/// Busy events in [events] that overlap [event].
List<CalendarEvent> conflictsFor(
  CalendarEvent event,
  List<CalendarEvent> events,
) => event.isBusy
    ? (events.where((e) => e.isBusy && event.overlaps(e)).toList()
        ..sort((a, b) => a.start.compareTo(b.start)))
    : const [];

/// Occurrences of [draft] within [horizon] that clash, with what they hit.
Map<CalendarEvent, List<CalendarEvent>> seriesConflicts(
  CalendarEvent draft,
  List<CalendarEvent> events, {
  Duration horizon = const Duration(days: 56),
}) {
  final to = draft.start.add(horizon);
  final others = occurrencesBetween(
    events.where((e) => e.id != draft.id),
    draft.start,
    to,
  );
  return {
    for (final occurrence in occurrencesBetween([draft], draft.start, to))
      if (conflictsFor(occurrence, others) case final hits when hits.isNotEmpty)
        occurrence: hits,
  };
}

/// Occurrences that touch [day], including ones that began earlier.
List<CalendarEvent> eventsOn(DateTime day, List<CalendarEvent> events) {
  final from = day.dateOnly;
  final to = DateTime(day.year, day.month, day.day + 1);
  return events
      .where(
        (e) =>
            e.start.isBefore(to) &&
            (e.end.isAfter(from) || e.start.isAtSameMomentAs(from)),
      )
      .toList()
    ..sort((a, b) {
      if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
      return a.start.compareTo(b.start);
    });
}

List<CalendarEvent> visibleEvents(
  List<CalendarEvent> events,
  List<EventCalendar> calendars,
) {
  final hidden = {
    for (final c in calendars)
      if (!c.visible) c.id,
  };
  return events.where((e) => !hidden.contains(e.calendarId)).toList();
}

/// First day of the week containing [day]. [weekStart] is an ISO weekday.
DateTime startOfWeek(DateTime day, {int weekStart = DateTime.monday}) =>
    DateTime(day.year, day.month, day.day - (day.weekday - weekStart) % 7);

/// Six weeks covering [month].
List<DateTime> monthGrid(DateTime month, {int weekStart = DateTime.monday}) {
  final first = startOfWeek(
    DateTime(month.year, month.month),
    weekStart: weekStart,
  );
  return List.generate(
    42,
    (i) => DateTime(first.year, first.month, first.day + i),
  );
}

/// Column assignment of a timed event inside a day view.
class PlacedEvent {
  const PlacedEvent(this.event, this.lane, this.lanes);

  final CalendarEvent event;
  final int lane;
  final int lanes;
}

/// Packs overlapping events side by side. Each group of transitively
/// overlapping events shares one column count.
List<PlacedEvent> layoutDay(List<CalendarEvent> events) {
  final sorted = events.where((e) => !e.allDay).toList()
    ..sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : b.end.compareTo(a.end);
    });
  final placed = <PlacedEvent>[];
  final group = <(CalendarEvent, int)>[];
  final laneEnds = <DateTime>[];
  void flush() {
    for (final (event, lane) in group) {
      placed.add(PlacedEvent(event, lane, laneEnds.length));
    }
    group.clear();
    laneEnds.clear();
  }

  for (final event in sorted) {
    if (laneEnds.every((end) => !end.isAfter(event.start))) flush();
    var lane = laneEnds.indexWhere((end) => !end.isAfter(event.start));
    if (lane < 0) {
      lane = laneEnds.length;
      laneEnds.add(event.end);
    } else {
      laneEnds[lane] = event.end;
    }
    group.add((event, lane));
  }
  flush();
  return placed;
}
