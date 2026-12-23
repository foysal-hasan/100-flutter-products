import 'package:packlight/core/core.dart';

import '../domain/gear.dart';
import '../domain/trip.dart';

RestRepository<Trip> tripRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/trips',
  fromJson: tripFromJson,
  toJson: tripToJson,
);

RestRepository<Gear> gearRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/gear',
  fromJson: (j) => Gear(
    id: j['id'] as String,
    name: j['name'] as String,
    category: ItemCategory.values.byName(j['category'] as String),
    grams: j['grams'] as int,
    millilitres: j['millilitres'] as int,
    restriction: Restriction.values.byName(j['restriction'] as String),
    note: j['note'] as String,
  ),
  toJson: (g) => {
    'id': g.id,
    'name': g.name,
    'category': g.category.name,
    'grams': g.grams,
    'millilitres': g.millilitres,
    'restriction': g.restriction.name,
    'note': g.note,
  },
);

RestRepository<PackTemplate> templateRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/templates',
      fromJson: (j) => PackTemplate(
        id: j['id'] as String,
        name: j['name'] as String,
        type: j['type'] as String,
        summary: j['summary'] as String,
        items: _items(j),
      ),
      toJson: templateToJson,
    );

Json templateToJson(PackTemplate t) => {
  'id': t.id,
  'name': t.name,
  'type': t.type,
  'summary': t.summary,
  'items': t.items.map(_itemToJson).toList(),
};

Trip tripFromJson(Json j) => Trip(
  id: j['id'] as String,
  name: j['name'] as String,
  type: j['type'] as String,
  departs: DateTime.parse(j['departs'] as String),
  nights: j['nights'] as int,
  low: j['low'] as int,
  high: j['high'] as int,
  isReviewed: j['isReviewed'] as bool,
  isReturning: j['isReturning'] as bool,
  luggage: [
    for (final l in (j['luggage'] as List<dynamic>).cast<Json>())
      Luggage(
        id: l['id'] as String,
        name: l['name'] as String,
        kind: LuggageKind.values.byName(l['kind'] as String),
        limitGrams: l['limitGrams'] as int,
        tareGrams: l['tareGrams'] as int,
        measuredGrams: l['measuredGrams'] as int?,
      ),
  ],
  items: _items(j),
  tasks: [
    for (final t in (j['tasks'] as List<dynamic>).cast<Json>())
      PrepTask(
        id: t['id'] as String,
        title: t['title'] as String,
        daysBefore: t['daysBefore'] as int,
        isDone: t['isDone'] as bool,
      ),
  ],
);

Json tripToJson(Trip t) => {
  'id': t.id,
  'name': t.name,
  'type': t.type,
  'departs': t.departs.toIso8601String(),
  'nights': t.nights,
  'low': t.low,
  'high': t.high,
  'isReviewed': t.isReviewed,
  'isReturning': t.isReturning,
  'luggage': [
    for (final l in t.luggage)
      {
        'id': l.id,
        'name': l.name,
        'kind': l.kind.name,
        'limitGrams': l.limitGrams,
        'tareGrams': l.tareGrams,
        'measuredGrams': l.measuredGrams,
      },
  ],
  'items': t.items.map(_itemToJson).toList(),
  'tasks': [
    for (final k in t.tasks)
      {
        'id': k.id,
        'title': k.title,
        'daysBefore': k.daysBefore,
        'isDone': k.isDone,
      },
  ],
};

List<PackItem> _items(Json j) =>
    (j['items'] as List<dynamic>).cast<Json>().map(_itemFromJson).toList();

PackItem _itemFromJson(Json j) => PackItem(
  id: j['id'] as String,
  name: j['name'] as String,
  category: ItemCategory.values.byName(j['category'] as String),
  grams: j['grams'] as int,
  quantity: j['quantity'] as int,
  isPacked: j['isPacked'] as bool,
  luggageId: j['luggageId'] as String?,
  isWorn: j['isWorn'] as bool,
  isLastMinute: j['isLastMinute'] as bool,
  millilitres: j['millilitres'] as int,
  restriction: Restriction.values.byName(j['restriction'] as String),
  gearId: j['gearId'] as String?,
  wasUsed: j['wasUsed'] as bool?,
);

Json _itemToJson(PackItem i) => {
  'id': i.id,
  'name': i.name,
  'category': i.category.name,
  'grams': i.grams,
  'quantity': i.quantity,
  'isPacked': i.isPacked,
  'luggageId': i.luggageId,
  'isWorn': i.isWorn,
  'isLastMinute': i.isLastMinute,
  'millilitres': i.millilitres,
  'restriction': i.restriction.name,
  'gearId': i.gearId,
  'wasUsed': i.wasUsed,
};
