import 'package:wanderly/core/core.dart';

import '../domain/booking.dart';
import '../domain/destination.dart';
import '../domain/expense.dart';
import '../domain/trip.dart';

RestRepository<Trip> tripRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/trips',
  fromJson: tripFromJson,
  toJson: tripToJson,
);

RestRepository<Destination> destinationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/destinations',
      fromJson: destinationFromJson,
      toJson: destinationToJson,
    );

RestRepository<Booking> bookingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/bookings',
  fromJson: bookingFromJson,
  toJson: bookingToJson,
);

RestRepository<Expense> expenseRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/expenses',
  fromJson: expenseFromJson,
  toJson: expenseToJson,
);

List<Json> _list(Json json, String key) =>
    (json[key] as List<dynamic>? ?? const []).cast<Json>();

Destination destinationFromJson(Json j) => Destination(
  id: j['id'] as String,
  name: j['name'] as String,
  country: j['country'] as String,
  style: j['style'] as String,
  about: j['about'] as String,
  dailyCost: (j['dailyCost'] as num).toDouble(),
  color: j['color'] as int,
  bestMonths: (j['bestMonths'] as List<dynamic>).cast<int>(),
  currency: j['currency'] as String,
  language: j['language'] as String,
  tip: j['tip'] as String,
  saved: j['saved'] as bool? ?? false,
  places: [
    for (final p in _list(j, 'places'))
      Place(
        name: p['name'] as String,
        kind: ActivityKind.values.byName(p['kind'] as String),
        about: p['about'] as String,
        duration: p['duration'] as int,
        cost: (p['cost'] as num).toDouble(),
      ),
  ],
);

Json destinationToJson(Destination d) => {
  'id': d.id,
  'name': d.name,
  'country': d.country,
  'style': d.style,
  'about': d.about,
  'dailyCost': d.dailyCost,
  'color': d.color,
  'bestMonths': d.bestMonths,
  'currency': d.currency,
  'language': d.language,
  'tip': d.tip,
  'saved': d.saved,
  'places': [
    for (final p in d.places)
      {
        'name': p.name,
        'kind': p.kind.name,
        'about': p.about,
        'duration': p.duration,
        'cost': p.cost,
      },
  ],
};

Trip tripFromJson(Json j) => Trip(
  id: j['id'] as String,
  title: j['title'] as String,
  place: j['place'] as String,
  start: DateTime.parse(j['start'] as String),
  days: j['days'] as int,
  budget: (j['budget'] as num).toDouble(),
  color: j['color'] as int,
  style: j['style'] as String? ?? 'City',
  currency: j['currency'] as String? ?? 'USD',
  destinationId: j['destinationId'] as String?,
  activities: [
    for (final a in _list(j, 'activities'))
      Activity(
        id: a['id'] as String,
        day: a['day'] as int,
        minutes: a['minutes'] as int,
        duration: a['duration'] as int? ?? 60,
        title: a['title'] as String,
        kind: ActivityKind.values.byName(a['kind'] as String),
        cost: (a['cost'] as num).toDouble(),
        note: a['note'] as String? ?? '',
        done: a['done'] as bool? ?? false,
      ),
  ],
  packing: [
    for (final p in _list(j, 'packing'))
      PackingItem(
        id: p['id'] as String,
        name: p['name'] as String,
        packed: p['packed'] as bool,
        group: p['group'] as String? ?? 'Essentials',
      ),
  ],
  companions: [
    for (final c in _list(j, 'companions'))
      Traveller(id: c['id'] as String, name: c['name'] as String),
  ],
  journal: [
    for (final e in _list(j, 'journal'))
      JournalEntry(
        day: e['day'] as int,
        text: e['text'] as String,
        mood: e['mood'] as int,
      ),
  ],
);

Json tripToJson(Trip t) => {
  'id': t.id,
  'title': t.title,
  'place': t.place,
  'start': t.start.toIso8601String(),
  'days': t.days,
  'budget': t.budget,
  'color': t.color,
  'style': t.style,
  'currency': t.currency,
  'destinationId': t.destinationId,
  'activities': [
    for (final a in t.activities)
      {
        'id': a.id,
        'day': a.day,
        'minutes': a.minutes,
        'duration': a.duration,
        'title': a.title,
        'kind': a.kind.name,
        'cost': a.cost,
        'note': a.note,
        'done': a.done,
      },
  ],
  'packing': [
    for (final p in t.packing)
      {'id': p.id, 'name': p.name, 'packed': p.packed, 'group': p.group},
  ],
  'companions': [
    for (final c in t.companions) {'id': c.id, 'name': c.name},
  ],
  'journal': [
    for (final e in t.journal) {'day': e.day, 'text': e.text, 'mood': e.mood},
  ],
};

Booking bookingFromJson(Json j) => Booking(
  id: j['id'] as String,
  tripId: j['tripId'] as String,
  kind: BookingKind.values.byName(j['kind'] as String),
  title: j['title'] as String,
  provider: j['provider'] as String,
  code: j['code'] as String,
  start: DateTime.parse(j['start'] as String),
  end: DateTime.parse(j['end'] as String),
  cost: (j['cost'] as num).toDouble(),
  cancelBy: j['cancelBy'] == null
      ? null
      : DateTime.parse(j['cancelBy'] as String),
  paid: j['paid'] as bool,
  cancelled: j['cancelled'] as bool? ?? false,
  address: j['address'] as String? ?? '',
  note: j['note'] as String? ?? '',
);

Json bookingToJson(Booking b) => {
  'id': b.id,
  'tripId': b.tripId,
  'kind': b.kind.name,
  'title': b.title,
  'provider': b.provider,
  'code': b.code,
  'start': b.start.toIso8601String(),
  'end': b.end.toIso8601String(),
  'cost': b.cost,
  'cancelBy': b.cancelBy?.toIso8601String(),
  'paid': b.paid,
  'cancelled': b.cancelled,
  'address': b.address,
  'note': b.note,
};

Expense expenseFromJson(Json j) => Expense(
  id: j['id'] as String,
  tripId: j['tripId'] as String,
  title: j['title'] as String,
  category: ActivityKind.values.byName(j['category'] as String),
  cents: j['cents'] as int,
  currency: j['currency'] as String,
  rate: (j['rate'] as num).toDouble(),
  date: DateTime.parse(j['date'] as String),
  paidBy: j['paidBy'] as String,
  sharedBy: (j['sharedBy'] as List<dynamic>).cast<String>(),
  isRepayment: j['isRepayment'] as bool? ?? false,
);

Json expenseToJson(Expense e) => {
  'id': e.id,
  'tripId': e.tripId,
  'title': e.title,
  'category': e.category.name,
  'cents': e.cents,
  'currency': e.currency,
  'rate': e.rate,
  'date': e.date.toIso8601String(),
  'paidBy': e.paidBy,
  'sharedBy': e.sharedBy,
  'isRepayment': e.isRepayment,
};
