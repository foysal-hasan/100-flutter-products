import 'package:museo/core/core.dart';

import '../domain/tour.dart';
import '../domain/visit.dart';

DateTime _date(Object? v) => DateTime.parse(v as String);

RestRepository<Album> albumRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/albums',
  fromJson: (json) => Album(
    id: json['id'] as String,
    name: json['name'] as String,
    works: (json['works'] as List<dynamic>).cast<String>(),
  ),
  toJson: (a) => {'id': a.id, 'name': a.name, 'works': a.works},
);

RestRepository<ArtNote> noteRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/notes',
  fromJson: (json) => ArtNote(
    id: json['id'] as String,
    text: json['text'] as String,
    date: _date(json['date']),
  ),
  toJson: (n) => {'id': n.id, 'text': n.text, 'date': n.date.toIso8601String()},
);

RestRepository<SeenWork> seenRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/seen',
  fromJson: (json) =>
      SeenWork(id: json['id'] as String, date: _date(json['date'])),
  toJson: (s) => {'id': s.id, 'date': s.date.toIso8601String()},
);

RestRepository<SlotSale> slotRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/slot_sales',
  fromJson: (json) => SlotSale(
    id: json['id'] as String,
    at: _date(json['at']),
    sold: json['sold'] as int,
  ),
  toJson: (s) => {'id': s.id, 'at': s.at.toIso8601String(), 'sold': s.sold},
);

RestRepository<Ticket> ticketRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/tickets',
  fromJson: (json) => Ticket(
    id: json['id'] as String,
    code: json['code'] as String,
    at: _date(json['at']),
    party: Party(
      adults: json['adults'] as int,
      concessions: json['concessions'] as int,
      children: json['children'] as int,
    ),
    paidCents: json['paidCents'] as int,
    exhibitionId: json['exhibitionId'] as String,
    cancelled: json['cancelled'] as bool,
  ),
  toJson: (t) => {
    'id': t.id,
    'code': t.code,
    'at': t.at.toIso8601String(),
    'adults': t.party.adults,
    'concessions': t.party.concessions,
    'children': t.party.children,
    'paidCents': t.paidCents,
    'exhibitionId': t.exhibitionId,
    'cancelled': t.cancelled,
  },
);

RestRepository<MuseumEvent> eventRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/events',
  fromJson: (json) => MuseumEvent(
    id: json['id'] as String,
    title: json['title'] as String,
    kind: json['kind'] as String,
    about: json['about'] as String,
    host: json['host'] as String,
    place: json['place'] as String,
    start: _date(json['start']),
    minutes: json['minutes'] as int,
    capacity: json['capacity'] as int,
    booked: json['booked'] as int,
    going: json['going'] as bool,
  ),
  toJson: (e) => {
    'id': e.id,
    'title': e.title,
    'kind': e.kind,
    'about': e.about,
    'host': e.host,
    'place': e.place,
    'start': e.start.toIso8601String(),
    'minutes': e.minutes,
    'capacity': e.capacity,
    'booked': e.booked,
    'going': e.going,
  },
);
