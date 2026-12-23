import 'package:meetly/core/core.dart';

import '../domain/agenda_template.dart';
import '../domain/meeting.dart';
import '../domain/person.dart';

List<Json> _list(Json json, String key) =>
    (json[key] as List<dynamic>? ?? const []).cast<Json>();

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

CrudRepository<Meeting> meetingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/meetings',
  fromJson: meetingFromJson,
  toJson: meetingToJson,
);

Meeting meetingFromJson(Json json) => Meeting(
  id: json['id'] as String,
  title: json['title'] as String,
  start: DateTime.parse(json['start'] as String),
  minutes: json['minutes'] as int? ?? 45,
  attendees: (json['attendees'] as List<dynamic>).cast<String>(),
  place: json['place'] as String? ?? '',
  purpose: json['purpose'] as String? ?? '',
  notes: json['notes'] as String? ?? '',
  parked: (json['parked'] as List<dynamic>? ?? const []).cast<String>(),
  seriesId: json['seriesId'] as String? ?? '',
  startedAt: _date(json['startedAt']),
  endedAt: _date(json['endedAt']),
  rating: json['rating'] as int? ?? 0,
  agenda: [
    for (final a in _list(json, 'agenda'))
      AgendaItem(
        id: a['id'] as String,
        text: a['text'] as String,
        done: a['done'] as bool? ?? false,
        minutes: a['minutes'] as int? ?? 10,
        ownerId: a['ownerId'] as String? ?? '',
        notes: a['notes'] as String? ?? '',
        secondsSpent: a['secondsSpent'] as int? ?? 0,
      ),
  ],
  decisions: [
    for (final d in _list(json, 'decisions'))
      Decision(
        id: d['id'] as String,
        text: d['text'] as String,
        reason: d['reason'] as String? ?? '',
        ownerId: d['ownerId'] as String? ?? '',
        replacedBy: d['replacedBy'] as String? ?? '',
      ),
  ],
  actions: [
    for (final a in _list(json, 'actions'))
      ActionItem(
        id: a['id'] as String,
        text: a['text'] as String,
        ownerId: a['ownerId'] as String,
        due: DateTime.parse(a['due'] as String),
        completedAt: _date(a['completedAt']),
        urgent: a['urgent'] as bool? ?? false,
      ),
  ],
);

Json meetingToJson(Meeting m) => {
  'id': m.id,
  'title': m.title,
  'start': m.start.toIso8601String(),
  'minutes': m.minutes,
  'attendees': m.attendees,
  'place': m.place,
  'purpose': m.purpose,
  'notes': m.notes,
  'parked': m.parked,
  'seriesId': m.seriesId,
  'startedAt': m.startedAt?.toIso8601String(),
  'endedAt': m.endedAt?.toIso8601String(),
  'rating': m.rating,
  'agenda': [
    for (final a in m.agenda)
      {
        'id': a.id,
        'text': a.text,
        'done': a.done,
        'minutes': a.minutes,
        'ownerId': a.ownerId,
        'notes': a.notes,
        'secondsSpent': a.secondsSpent,
      },
  ],
  'decisions': [
    for (final d in m.decisions)
      {
        'id': d.id,
        'text': d.text,
        'reason': d.reason,
        'ownerId': d.ownerId,
        'replacedBy': d.replacedBy,
      },
  ],
  'actions': [
    for (final a in m.actions)
      {
        'id': a.id,
        'text': a.text,
        'ownerId': a.ownerId,
        'due': a.due.toIso8601String(),
        'completedAt': a.completedAt?.toIso8601String(),
        'urgent': a.urgent,
      },
  ],
};

CrudRepository<Person> personRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/people',
  fromJson: (json) => Person(
    id: json['id'] as String,
    name: json['name'] as String,
    role: json['role'] as String? ?? '',
    email: json['email'] as String? ?? '',
  ),
  toJson: (p) => {'id': p.id, 'name': p.name, 'role': p.role, 'email': p.email},
);

CrudRepository<AgendaTemplate> templateRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/templates',
      fromJson: (json) => AgendaTemplate(
        id: json['id'] as String,
        name: json['name'] as String,
        purpose: json['purpose'] as String? ?? '',
        topics: [
          for (final t in _list(json, 'topics'))
            (t['text'] as String, t['minutes'] as int),
        ],
      ),
      toJson: (t) => {
        'id': t.id,
        'name': t.name,
        'purpose': t.purpose,
        'topics': [
          for (final (text, minutes) in t.topics)
            {'text': text, 'minutes': minutes},
        ],
      },
    );
