import 'package:propertypro/core/core.dart';

import '../domain/offer.dart';
import '../domain/property.dart';
import '../domain/search.dart';
import '../domain/viewing.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

List<Json> _list(Object? value) => (value! as List<dynamic>).cast<Json>();

Set<T> _enums<T extends Enum>(Object? value, List<T> values) => {
  for (final name in value! as List<dynamic>) values.byName(name as String),
};

List<ListingEvent> _events(Object? value) => [
  for (final e in _list(value))
    ListingEvent(_date(e['at']), e['actor'] as String, e['text'] as String),
];

List<Json> _eventsToJson(List<ListingEvent> events) => [
  for (final e in events)
    {'at': e.at.toIso8601String(), 'actor': e.actor, 'text': e.text},
];

Property propertyFromJson(Json json) => Property(
  id: json['id'] as String,
  title: json['title'] as String,
  area: json['area'] as String,
  type: PropertyType.values.byName(json['type'] as String),
  beds: json['beds'] as int,
  baths: json['baths'] as int,
  sqft: json['sqft'] as int,
  year: json['year'] as int,
  description: json['description'] as String,
  features: (json['features'] as List<dynamic>).cast<String>(),
  agentId: json['agentId'] as String,
  prices: [
    for (final p in _list(json['prices']))
      PricePoint(_date(p['at']), p['price'] as int),
  ],
  monthlyFee: json['monthlyFee'] as int,
  status: ListingStatus.values.byName(json['status'] as String),
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
  views: json['views'] as int,
  events: _events(json['events']),
);

Json propertyToJson(Property p) => {
  'id': p.id,
  'title': p.title,
  'area': p.area,
  'type': p.type.name,
  'beds': p.beds,
  'baths': p.baths,
  'sqft': p.sqft,
  'year': p.year,
  'description': p.description,
  'features': p.features,
  'agentId': p.agentId,
  'prices': [
    for (final v in p.prices) {'at': v.at.toIso8601String(), 'price': v.price},
  ],
  'monthlyFee': p.monthlyFee,
  'status': p.status.name,
  'x': p.x,
  'y': p.y,
  'views': p.views,
  'events': _eventsToJson(p.events),
};

Agent agentFromJson(Json json) => Agent(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  bio: json['bio'] as String,
  sales: json['sales'] as int,
  since: json['since'] as int,
);

Json agentToJson(Agent a) => {
  'id': a.id,
  'name': a.name,
  'phone': a.phone,
  'bio': a.bio,
  'sales': a.sales,
  'since': a.since,
};

SavedHome savedHomeFromJson(Json json) => SavedHome(
  id: json['id'] as String,
  savedAt: _date(json['savedAt']),
  note: json['note'] as String,
);

Json savedHomeToJson(SavedHome s) => {
  'id': s.id,
  'savedAt': s.savedAt.toIso8601String(),
  'note': s.note,
};

HomeFilter _filterFromJson(Json json) => HomeFilter(
  query: json['query'] as String,
  types: _enums(json['types'], PropertyType.values),
  areas: {...(json['areas'] as List<dynamic>).cast<String>()},
  features: {...(json['features'] as List<dynamic>).cast<String>()},
  minPrice: json['minPrice'] as int,
  maxPrice: json['maxPrice'] as int,
  minBeds: json['minBeds'] as int,
  minBaths: json['minBaths'] as int,
  minSqft: json['minSqft'] as int,
  reducedOnly: json['reducedOnly'] as bool,
  sort: HomeSort.values.byName(json['sort'] as String),
);

Json _filterToJson(HomeFilter f) => {
  'query': f.query,
  'types': [for (final t in f.types) t.name],
  'areas': f.areas.toList(),
  'features': f.features.toList(),
  'minPrice': f.minPrice,
  'maxPrice': f.maxPrice,
  'minBeds': f.minBeds,
  'minBaths': f.minBaths,
  'minSqft': f.minSqft,
  'reducedOnly': f.reducedOnly,
  'sort': f.sort.name,
};

SavedSearch searchFromJson(Json json) => SavedSearch(
  id: json['id'] as String,
  name: json['name'] as String,
  filter: _filterFromJson(json['filter'] as Json),
  checkedAt: _date(json['checkedAt']),
);

Json searchToJson(SavedSearch s) => {
  'id': s.id,
  'name': s.name,
  'filter': _filterToJson(s.filter),
  'checkedAt': s.checkedAt.toIso8601String(),
};

Viewing viewingFromJson(Json json) => Viewing(
  id: json['id'] as String,
  propertyId: json['propertyId'] as String,
  agentId: json['agentId'] as String,
  at: _date(json['at']),
  visitor: json['visitor'] as String,
  isMine: json['isMine'] as bool,
  isVideo: json['isVideo'] as bool,
  status: ViewingStatus.values.byName(json['status'] as String),
  stars: json['stars'] as int,
  feedback: json['feedback'] as String,
  events: _events(json['events']),
);

Json viewingToJson(Viewing v) => {
  'id': v.id,
  'propertyId': v.propertyId,
  'agentId': v.agentId,
  'at': v.at.toIso8601String(),
  'visitor': v.visitor,
  'isMine': v.isMine,
  'isVideo': v.isVideo,
  'status': v.status.name,
  'stars': v.stars,
  'feedback': v.feedback,
  'events': _eventsToJson(v.events),
};

Offer offerFromJson(Json json) => Offer(
  id: json['id'] as String,
  propertyId: json['propertyId'] as String,
  amount: json['amount'] as int,
  depositPercent: json['depositPercent'] as int,
  closeDays: json['closeDays'] as int,
  expiresAt: _date(json['expiresAt']),
  buyer: json['buyer'] as String,
  isMine: json['isMine'] as bool,
  conditions: _enums(json['conditions'], Condition.values),
  counter: json['counter'] as int,
  message: json['message'] as String,
  savedStatus: OfferStatus.values.byName(json['status'] as String),
  events: _events(json['events']),
);

Json offerToJson(Offer o) => {
  'id': o.id,
  'propertyId': o.propertyId,
  'amount': o.amount,
  'depositPercent': o.depositPercent,
  'closeDays': o.closeDays,
  'expiresAt': o.expiresAt.toIso8601String(),
  'buyer': o.buyer,
  'isMine': o.isMine,
  'conditions': [for (final c in o.conditions) c.name],
  'counter': o.counter,
  'message': o.message,
  'status': o.savedStatus.name,
  'events': _eventsToJson(o.events),
};
