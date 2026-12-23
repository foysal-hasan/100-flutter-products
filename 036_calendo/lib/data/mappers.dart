import 'package:calendo/core/core.dart';

import '../domain/contact.dart';
import '../domain/event.dart';
import '../domain/event_template.dart';
import '../domain/recurrence.dart';

CrudRepository<CalendarEvent> eventRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/events',
  fromJson: eventFromJson,
  toJson: eventToJson,
);

CalendarEvent eventFromJson(Json json) => CalendarEvent(
  id: json['id'] as String,
  title: json['title'] as String,
  calendarId: json['calendarId'] as String,
  start: DateTime.parse(json['start'] as String),
  end: DateTime.parse(json['end'] as String),
  allDay: json['allDay'] as bool? ?? false,
  location: json['location'] as String? ?? '',
  notes: json['notes'] as String? ?? '',
  recurrence: _recurrenceFromJson(json['recurrence'] as Json?),
  excluded: [
    for (final day in json['excluded'] as List<dynamic>? ?? const [])
      DateTime.parse(day as String),
  ],
  guests: {
    for (final entry in (json['guests'] as Json? ?? const {}).entries)
      entry.key: _rsvp(entry.value),
  },
  reminders: (json['reminders'] as List<dynamic>? ?? const []).cast<int>(),
  organizerId: json['organizerId'] as String? ?? '',
  response: json['response'] == null ? Rsvp.accepted : _rsvp(json['response']),
);

Json eventToJson(CalendarEvent e) => {
  'id': e.id,
  'title': e.title,
  'calendarId': e.calendarId,
  'start': e.start.toIso8601String(),
  'end': e.end.toIso8601String(),
  'allDay': e.allDay,
  'location': e.location,
  'notes': e.notes,
  'recurrence': e.recurrence.repeats
      ? {
          'frequency': e.recurrence.frequency.name,
          'interval': e.recurrence.interval,
          'weekdays': e.recurrence.weekdays.toList(),
          'until': e.recurrence.until?.toIso8601String(),
          'count': e.recurrence.count,
        }
      : null,
  'excluded': [for (final day in e.excluded) day.toIso8601String()],
  'guests': e.guests.map((id, reply) => MapEntry(id, reply.name)),
  'reminders': e.reminders,
  'organizerId': e.organizerId,
  'response': e.response.name,
};

Rsvp _rsvp(Object? name) => Rsvp.values.asNameMap()[name] ?? Rsvp.pending;

Recurrence _recurrenceFromJson(Json? json) {
  if (json == null) return Recurrence.never;
  final until = json['until'] as String?;
  return Recurrence(
    frequency:
        Frequency.values.asNameMap()[json['frequency']] ?? Frequency.never,
    interval: json['interval'] as int? ?? 1,
    weekdays: (json['weekdays'] as List<dynamic>? ?? const [])
        .cast<int>()
        .toSet(),
    until: until == null ? null : DateTime.parse(until),
    count: json['count'] as int?,
  );
}

CrudRepository<EventCalendar> calendarRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/calendars',
      fromJson: (json) => EventCalendar(
        id: json['id'] as String,
        name: json['name'] as String,
        color: json['color'] as int,
        visible: json['visible'] as bool? ?? true,
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'color': c.color,
        'visible': c.visible,
      },
    );

CrudRepository<Contact> contactRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/contacts',
  fromJson: (json) => Contact(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    role: json['role'] as String? ?? '',
    busy: [
      for (final block
          in (json['busy'] as List<dynamic>? ?? const []).cast<Json>())
        BusyBlock(
          block['weekday'] as int,
          block['from'] as int,
          block['to'] as int,
        ),
    ],
  ),
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'email': c.email,
    'role': c.role,
    'busy': [
      for (final b in c.busy)
        {'weekday': b.weekday, 'from': b.from, 'to': b.to},
    ],
  },
);

CrudRepository<EventTemplate> templateRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/templates',
      fromJson: (json) => EventTemplate(
        id: json['id'] as String,
        title: json['title'] as String,
        calendarId: json['calendarId'] as String,
        minutes: json['minutes'] as int,
        location: json['location'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      ),
      toJson: (t) => {
        'id': t.id,
        'title': t.title,
        'calendarId': t.calendarId,
        'minutes': t.minutes,
        'location': t.location,
        'notes': t.notes,
      },
    );
