import 'package:pantrypal/core/core.dart';

import '../domain/pantry_event.dart';
import '../domain/pantry_item.dart';
import '../domain/shopping.dart';
import '../domain/storage_spot.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

FoodGroup _group(Object? value) => FoodGroup.values.byName(value! as String);

RestRepository<PantryItem> pantryRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/items',
  fromJson: (j) => PantryItem(
    id: j['id'] as String,
    name: j['name'] as String,
    group: _group(j['group']),
    art: j['art'] as String,
    spotId: j['spotId'] as String,
    unit: j['unit'] as String,
    minimum: j['minimum'] as int,
    target: j['target'] as int,
    shelfDays: j['shelfDays'] as int,
    openDays: j['openDays'] as int?,
    price: j['price'] as int,
    note: j['note'] as String,
    batches: [
      for (final b in (j['batches'] as List<dynamic>).cast<Json>())
        Batch(
          id: b['id'] as String,
          quantity: b['quantity'] as int,
          expiresOn: _date(b['expiresOn']),
          addedOn: _date(b['addedOn']),
          openedOn: b['openedOn'] == null ? null : _date(b['openedOn']),
        ),
    ],
  ),
  toJson: (i) => {
    'id': i.id,
    'name': i.name,
    'group': i.group.name,
    'art': i.art,
    'spotId': i.spotId,
    'unit': i.unit,
    'minimum': i.minimum,
    'target': i.target,
    'shelfDays': i.shelfDays,
    'openDays': i.openDays,
    'price': i.price,
    'note': i.note,
    'batches': [
      for (final b in i.batches)
        {
          'id': b.id,
          'quantity': b.quantity,
          'expiresOn': b.expiresOn.toIso8601String(),
          'addedOn': b.addedOn.toIso8601String(),
          'openedOn': b.openedOn?.toIso8601String(),
        },
    ],
  },
);

RestRepository<StorageSpot> spotRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/spots',
  fromJson: (j) => StorageSpot(
    id: j['id'] as String,
    name: j['name'] as String,
    kind: SpotKind.values.byName(j['kind'] as String),
  ),
  toJson: (s) => {'id': s.id, 'name': s.name, 'kind': s.kind.name},
);

RestRepository<PantryEvent> eventRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/events',
  fromJson: (j) => PantryEvent(
    id: j['id'] as String,
    kind: EventKind.values.byName(j['kind'] as String),
    itemId: j['itemId'] as String,
    itemName: j['itemName'] as String,
    group: _group(j['group']),
    quantity: j['quantity'] as int,
    unit: j['unit'] as String,
    value: j['value'] as int,
    at: _date(j['at']),
    by: j['by'] as String,
    reason: j['reason'] as String,
  ),
  toJson: (e) => {
    'id': e.id,
    'kind': e.kind.name,
    'itemId': e.itemId,
    'itemName': e.itemName,
    'group': e.group.name,
    'quantity': e.quantity,
    'unit': e.unit,
    'value': e.value,
    'at': e.at.toIso8601String(),
    'by': e.by,
    'reason': e.reason,
  },
);

RestRepository<ShoppingEntry> shoppingRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/shopping',
      fromJson: (j) => ShoppingEntry(
        id: j['id'] as String,
        name: j['name'] as String,
        quantity: j['quantity'] as int,
        unit: j['unit'] as String,
        group: _group(j['group']),
        price: j['price'] as int,
        itemId: j['itemId'] as String?,
        inCart: j['inCart'] as bool,
        skipped: j['skipped'] as bool,
      ),
      toJson: (e) => {
        'id': e.id,
        'name': e.name,
        'quantity': e.quantity,
        'unit': e.unit,
        'group': e.group.name,
        'price': e.price,
        'itemId': e.itemId,
        'inCart': e.inCart,
        'skipped': e.skipped,
      },
    );
