import 'package:helpdesk/core/core.dart';

import '../domain/library.dart';
import '../domain/people.dart';
import '../domain/sla.dart';
import '../domain/ticket.dart';
import '../domain/ticket_view.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<T> _list<T>(Object? value, T Function(Json json) map) =>
    ((value ?? const <dynamic>[]) as List<dynamic>)
        .cast<Json>()
        .map(map)
        .toList();

Set<T> _set<T extends Enum>(Object? value, List<T> values) => {
  for (final name in (value as List<dynamic>).cast<String>())
    values.byName(name),
};

Ticket ticketFromJson(Json json) => Ticket(
  id: json['id'] as String,
  subject: json['subject'] as String,
  customerId: json['customerId'] as String,
  priority: Priority.values.byName(json['priority'] as String),
  topic: Topic.values.byName(json['topic'] as String),
  channel: Channel.values.byName(json['channel'] as String),
  status: TicketStatus.values.byName(json['status'] as String),
  assigneeId: json['assigneeId'] as String,
  tags: (json['tags'] as List<dynamic>).cast<String>(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  solvedAt: _date(json['solvedAt']),
  rating: json['rating'] as int?,
  mergedInto: json['mergedInto'] as String? ?? '',
  messages: _list(
    json['messages'],
    (m) => Message(
      authorId: m['authorId'] as String,
      body: m['body'] as String,
      sentAt: DateTime.parse(m['sentAt'] as String),
      kind: MessageKind.values.byName(m['kind'] as String),
    ),
  ),
  events: _list(
    json['events'],
    (e) => TicketEvent(
      at: DateTime.parse(e['at'] as String),
      actorId: e['actorId'] as String,
      text: e['text'] as String,
    ),
  ),
  pauses: _list(
    json['pauses'],
    (p) => Pause(DateTime.parse(p['from'] as String), _date(p['to'])),
  ),
);

Json ticketToJson(Ticket t) => {
  'id': t.id,
  'subject': t.subject,
  'customerId': t.customerId,
  'priority': t.priority.name,
  'topic': t.topic.name,
  'channel': t.channel.name,
  'status': t.status.name,
  'assigneeId': t.assigneeId,
  'tags': t.tags,
  'createdAt': t.createdAt.toIso8601String(),
  'solvedAt': t.solvedAt?.toIso8601String(),
  'rating': t.rating,
  'mergedInto': t.mergedInto,
  'messages': [
    for (final m in t.messages)
      {
        'authorId': m.authorId,
        'body': m.body,
        'sentAt': m.sentAt.toIso8601String(),
        'kind': m.kind.name,
      },
  ],
  'events': [
    for (final e in t.events)
      {'at': e.at.toIso8601String(), 'actorId': e.actorId, 'text': e.text},
  ],
  'pauses': [
    for (final p in t.pauses)
      {'from': p.from.toIso8601String(), 'to': p.to?.toIso8601String()},
  ],
};

Customer customerFromJson(Json json) => Customer(
  id: json['id'] as String,
  name: json['name'] as String,
  email: json['email'] as String,
  company: json['company'] as String,
  plan: Plan.values.byName(json['plan'] as String),
  since: DateTime.parse(json['since'] as String),
  phone: json['phone'] as String? ?? '',
  note: json['note'] as String? ?? '',
);

Json customerToJson(Customer c) => {
  'id': c.id,
  'name': c.name,
  'email': c.email,
  'company': c.company,
  'plan': c.plan.name,
  'since': c.since.toIso8601String(),
  'phone': c.phone,
  'note': c.note,
};

Agent agentFromJson(Json json) => Agent(
  id: json['id'] as String,
  name: json['name'] as String,
  team: Topic.values.byName(json['team'] as String),
  online: json['online'] as bool,
  capacity: json['capacity'] as int,
);

Json agentToJson(Agent a) => {
  'id': a.id,
  'name': a.name,
  'team': a.team.name,
  'online': a.online,
  'capacity': a.capacity,
};

Macro macroFromJson(Json json) => Macro(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  topic: Topic.values.asNameMap()[json['topic']],
  statusAfter: TicketStatus.values.asNameMap()[json['statusAfter']],
  uses: json['uses'] as int,
);

Json macroToJson(Macro m) => {
  'id': m.id,
  'title': m.title,
  'body': m.body,
  'topic': m.topic?.name,
  'statusAfter': m.statusAfter?.name,
  'uses': m.uses,
};

Article articleFromJson(Json json) => Article(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  topic: Topic.values.byName(json['topic'] as String),
  authorId: json['authorId'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  published: json['published'] as bool,
  helpful: json['helpful'] as int,
  unhelpful: json['unhelpful'] as int,
);

Json articleToJson(Article a) => {
  'id': a.id,
  'title': a.title,
  'body': a.body,
  'topic': a.topic.name,
  'authorId': a.authorId,
  'updatedAt': a.updatedAt.toIso8601String(),
  'published': a.published,
  'helpful': a.helpful,
  'unhelpful': a.unhelpful,
};

SlaPolicy policyFromJson(Json json) => SlaPolicy(
  priority: Priority.values.byName(json['id'] as String),
  responseHours: json['responseHours'] as int,
  resolutionHours: json['resolutionHours'] as int,
  officeHoursOnly: json['officeHoursOnly'] as bool,
);

Json policyToJson(SlaPolicy p) => {
  'id': p.id,
  'responseHours': p.responseHours,
  'resolutionHours': p.resolutionHours,
  'officeHoursOnly': p.officeHoursOnly,
};

TicketView viewFromJson(Json json) => TicketView(
  id: json['id'] as String,
  name: json['name'] as String,
  statuses: _set(json['statuses'], TicketStatus.values),
  priorities: _set(json['priorities'], Priority.values),
  topics: _set(json['topics'], Topic.values),
  slaStates: _set(json['slaStates'], SlaState.values),
  assigneeId: json['assigneeId'] as String?,
  sort: TicketSort.values.byName(json['sort'] as String),
);

Json viewToJson(TicketView v) => {
  'id': v.id,
  'name': v.name,
  'statuses': [for (final s in v.statuses) s.name],
  'priorities': [for (final p in v.priorities) p.name],
  'topics': [for (final t in v.topics) t.name],
  'slaStates': [for (final s in v.slaStates) s.name],
  'assigneeId': v.assigneeId,
  'sort': v.sort.name,
};
