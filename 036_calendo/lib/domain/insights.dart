import 'package:calendo/core/core.dart' show DateOnly;

import 'availability.dart';
import 'calendar_prefs.dart';
import 'event.dart';
import 'timeline.dart';

/// Where one week's time goes.
class WeekInsights {
  const WeekInsights({
    required this.byCalendar,
    required this.byDay,
    required this.withPeople,
    required this.freeWork,
    required this.longestFocus,
    required this.eventCount,
  });

  /// Scheduled minutes per calendar id, largest first.
  final Map<String, int> byCalendar;

  /// Busy minutes for each of the seven days; overlaps count once.
  final List<int> byDay;

  /// Scheduled minutes in events with guests.
  final int withPeople;

  /// Unscheduled minutes within working hours.
  final int freeWork;

  /// Longest uninterrupted working gap.
  final TimeSlot? longestFocus;
  final int eventCount;

  int get total => byDay.fold(0, (sum, minutes) => sum + minutes);

  /// Index of the busiest day, or null for an empty week.
  int? get busiest {
    if (total == 0) return null;
    var best = 0;
    for (var i = 1; i < byDay.length; i++) {
      if (byDay[i] > byDay[best]) best = i;
    }
    return best;
  }
}

WeekInsights weekInsights({
  required List<CalendarEvent> occurrences,
  required DateTime weekStart,
  required CalendarPrefs prefs,
}) {
  DateTime dayAt(int i, [int hour = 0]) =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + i, hour);
  int within(TimeSlot s, DateTime from, DateTime to) {
    final start = s.start.isBefore(from) ? from : s.start;
    final end = s.end.isAfter(to) ? to : s.end;
    return end.isAfter(start) ? end.difference(start).inMinutes : 0;
  }

  final from = weekStart.dateOnly;
  final busy = occurrences.where(
    (e) => e.isBusy && e.start.isBefore(dayAt(7)) && e.end.isAfter(from),
  );
  final byCalendar = <String, int>{};
  var withPeople = 0;
  for (final e in busy) {
    final minutes = within(TimeSlot(e.start, e.end), from, dayAt(7));
    byCalendar.update(
      e.calendarId,
      (m) => m + minutes,
      ifAbsent: () => minutes,
    );
    if (e.guests.isNotEmpty || e.isInvitation) withPeople += minutes;
  }
  final merged = mergeSlots(busy.map((e) => TimeSlot(e.start, e.end)));
  TimeSlot? longest;
  var freeWork = 0;
  for (var i = 0; i < 7; i++) {
    if (!prefs.isWorkday(dayAt(i))) continue;
    for (final gap in freeSlots(
      eventsOn(dayAt(i), busy.toList()).map((e) => TimeSlot(e.start, e.end)),
      dayAt(i, prefs.workStart),
      dayAt(i, prefs.workEnd),
    )) {
      freeWork += gap.duration.inMinutes;
      if (longest == null || gap.duration > longest.duration) longest = gap;
    }
  }
  return WeekInsights(
    byCalendar: Map.fromEntries(
      byCalendar.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    ),
    byDay: [
      for (var i = 0; i < 7; i++)
        merged.fold(0, (sum, s) => sum + within(s, dayAt(i), dayAt(i + 1))),
    ],
    withPeople: withPeople,
    freeWork: freeWork,
    longestFocus: longest,
    eventCount: busy.length,
  );
}
