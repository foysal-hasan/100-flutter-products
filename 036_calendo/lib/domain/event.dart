import 'package:calendo/core/core.dart' show DateOnly, Entity;

import 'recurrence.dart';

class EventCalendar extends Entity {
  const EventCalendar({
    required this.id,
    required this.name,
    required this.color,
    this.visible = true,
  });

  @override
  final String id;
  final String name;

  /// ARGB colour value.
  final int color;
  final bool visible;

  EventCalendar copyWith({String? name, int? color, bool? visible}) =>
      EventCalendar(
        id: id,
        name: name ?? this.name,
        color: color ?? this.color,
        visible: visible ?? this.visible,
      );

  @override
  List<Object?> get props => [id, name, color, visible];
}

enum Rsvp {
  pending('Awaiting reply'),
  accepted('Going'),
  maybe('Maybe'),
  declined('Not going');

  const Rsvp(this.label);

  final String label;
}

/// A single event or a repeating series. Occurrences of a series are copies
/// with the same [id] and a shifted [start].
class CalendarEvent extends Entity {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.calendarId,
    required this.start,
    required this.end,
    this.allDay = false,
    this.location = '',
    this.notes = '',
    this.recurrence = Recurrence.never,
    this.excluded = const [],
    this.guests = const {},
    this.reminders = const [],
    this.organizerId = '',
    this.response = Rsvp.accepted,
  });

  @override
  final String id;
  final String title;
  final String calendarId;
  final DateTime start;

  /// Exclusive. All-day events end at midnight after their last day.
  final DateTime end;
  final bool allDay;
  final String location;
  final String notes;
  final Recurrence recurrence;

  /// Days on which the series does not take place.
  final List<DateTime> excluded;

  /// Contact id to reply.
  final Map<String, Rsvp> guests;

  /// Minutes before the start.
  final List<int> reminders;

  /// Contact who sent the invitation. Empty when the user is the organiser.
  final String organizerId;

  /// The user's own reply.
  final Rsvp response;

  Duration get duration => end.difference(start);
  bool get isInvitation => organizerId.isNotEmpty;

  /// Whether the event occupies time: all-day and declined events do not.
  bool get isBusy => !allDay && response != Rsvp.declined;

  /// Number of calendar days an all-day event covers.
  int get dayCount => daysBetween(start, end).clamp(1, 366);

  /// Last day the event touches.
  DateTime get lastDay => end.isAfter(start)
      ? end.subtract(const Duration(microseconds: 1)).dateOnly
      : start.dateOnly;

  /// Back-to-back events do not overlap.
  bool overlaps(CalendarEvent other) =>
      id != other.id && start.isBefore(other.end) && other.start.isBefore(end);

  /// The same event moved to [newStart], keeping its length.
  CalendarEvent at(DateTime newStart) => copyWith(
    start: newStart,
    end: allDay
        ? DateTime(newStart.year, newStart.month, newStart.day + dayCount)
        : newStart.add(duration),
  );

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? calendarId,
    DateTime? start,
    DateTime? end,
    bool? allDay,
    String? location,
    String? notes,
    Recurrence? recurrence,
    List<DateTime>? excluded,
    Map<String, Rsvp>? guests,
    List<int>? reminders,
    Rsvp? response,
  }) => CalendarEvent(
    id: id ?? this.id,
    title: title ?? this.title,
    calendarId: calendarId ?? this.calendarId,
    start: start ?? this.start,
    end: end ?? this.end,
    allDay: allDay ?? this.allDay,
    location: location ?? this.location,
    notes: notes ?? this.notes,
    recurrence: recurrence ?? this.recurrence,
    excluded: excluded ?? this.excluded,
    guests: guests ?? this.guests,
    reminders: reminders ?? this.reminders,
    organizerId: organizerId,
    response: response ?? this.response,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    calendarId,
    start,
    end,
    allDay,
    location,
    notes,
    recurrence,
    excluded,
    guests,
    reminders,
    organizerId,
    response,
  ];
}

/// Calendar days from [a] to [b], unaffected by daylight saving.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
