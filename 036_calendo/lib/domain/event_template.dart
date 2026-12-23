import 'package:calendo/core/core.dart' show Entity;

import 'event.dart';

/// Reusable starting point for a new event.
class EventTemplate extends Entity {
  const EventTemplate({
    required this.id,
    required this.title,
    required this.calendarId,
    required this.minutes,
    this.location = '',
    this.notes = '',
  });

  factory EventTemplate.fromEvent(CalendarEvent event, String id) =>
      EventTemplate(
        id: id,
        title: event.title,
        calendarId: event.calendarId,
        minutes: event.allDay ? 60 : event.duration.inMinutes,
        location: event.location,
        notes: event.notes,
      );

  @override
  final String id;
  final String title;
  final String calendarId;
  final int minutes;
  final String location;
  final String notes;

  CalendarEvent startingAt(DateTime start) => CalendarEvent(
    id: '',
    title: title,
    calendarId: calendarId,
    start: start,
    end: start.add(Duration(minutes: minutes)),
    location: location,
    notes: notes,
  );

  @override
  List<Object?> get props => [id, title, calendarId, minutes, location, notes];
}
