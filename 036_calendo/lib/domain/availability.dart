import 'package:calendo/core/core.dart' show Equatable;

import 'calendar_prefs.dart';
import 'contact.dart';
import 'event.dart';
import 'timeline.dart';

class TimeSlot extends Equatable {
  const TimeSlot(this.start, this.end);

  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);

  @override
  List<Object?> get props => [start, end];
}

/// Merges overlapping and touching [slots].
List<TimeSlot> mergeSlots(Iterable<TimeSlot> slots) {
  final merged = <TimeSlot>[];
  for (final slot
      in slots.toList()..sort((a, b) => a.start.compareTo(b.start))) {
    final last = merged.lastOrNull;
    if (last != null && !slot.start.isAfter(last.end)) {
      if (slot.end.isAfter(last.end)) {
        merged.last = TimeSlot(last.start, slot.end);
      }
    } else {
      merged.add(slot);
    }
  }
  return merged;
}

/// Gaps between [busy] inside `[from, to)`.
List<TimeSlot> freeSlots(Iterable<TimeSlot> busy, DateTime from, DateTime to) {
  final free = <TimeSlot>[];
  var cursor = from;
  for (final slot in mergeSlots(busy)) {
    if (!slot.end.isAfter(cursor)) continue;
    if (!slot.start.isBefore(to)) break;
    if (slot.start.isAfter(cursor)) free.add(TimeSlot(cursor, slot.start));
    cursor = slot.end;
  }
  if (cursor.isBefore(to)) free.add(TimeSlot(cursor, to));
  return free;
}

/// Meeting times that suit the user and every guest, within working hours.
/// Suggestions start on the half hour, never in the past, and do not overlap.
List<TimeSlot> suggestTimes({
  required List<CalendarEvent> occurrences,
  required List<Contact> guests,
  required DateTime firstDay,
  required int days,
  required Duration duration,
  required CalendarPrefs prefs,
  required DateTime now,
  int perDay = 4,
}) {
  final result = <TimeSlot>[];
  for (var i = 0; i < days; i++) {
    final day = DateTime(firstDay.year, firstDay.month, firstDay.day + i);
    if (!prefs.isWorkday(day)) continue;
    DateTime at(int minutes) =>
        DateTime(day.year, day.month, day.day, 0, minutes);
    final busy = [
      for (final e in eventsOn(day, occurrences))
        if (e.isBusy) TimeSlot(e.start, e.end),
      for (final guest in guests)
        for (final b in guest.busy)
          if (b.weekday == day.weekday) TimeSlot(at(b.from), at(b.to)),
    ];
    var found = 0;
    for (final gap in freeSlots(
      busy,
      at(prefs.workStart * 60),
      at(prefs.workEnd * 60),
    )) {
      var start = _nextHalfHour(gap.start.isBefore(now) ? now : gap.start);
      while (found < perDay && !start.add(duration).isAfter(gap.end)) {
        result.add(TimeSlot(start, start.add(duration)));
        start = _nextHalfHour(start.add(duration));
        found++;
      }
    }
  }
  return result;
}

DateTime _nextHalfHour(DateTime t) {
  final base = DateTime(t.year, t.month, t.day, t.hour, t.minute < 30 ? 0 : 30);
  return base.isBefore(t)
      ? DateTime(base.year, base.month, base.day, base.hour, base.minute + 30)
      : base;
}
