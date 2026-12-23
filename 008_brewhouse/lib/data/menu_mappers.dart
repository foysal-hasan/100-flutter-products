import 'package:brewhouse/core/core.dart';

import '../domain/drink_config.dart';
import '../domain/menu_item.dart';
import '../domain/store.dart';
import '../domain/usual.dart';

List<String> _strings(Object? value) =>
    (value! as List<dynamic>).cast<String>();

MenuItem menuFromJson(Json j) => MenuItem(
  id: j['id'] as String,
  name: j['name'] as String,
  category: j['category'] as String,
  note: j['note'] as String,
  description: j['description'] as String,
  price: j['price'] as int,
  color: j['color'] as int,
  art: j['art'] as String,
  caffeine: j['caffeine'] as int,
  kcal: j['kcal'] as int,
  takesMilk: j['takesMilk'] as bool,
  containsDairy: j['containsDairy'] as bool,
  isSeasonal: j['isSeasonal'] as bool,
  soldOutAt: _strings(j['soldOutAt']),
);

RestRepository<MenuItem> menuRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/menu',
  fromJson: menuFromJson,
  toJson: (m) => {
    'id': m.id,
    'name': m.name,
    'category': m.category,
    'note': m.note,
    'description': m.description,
    'price': m.price,
    'color': m.color,
    'art': m.art,
    'caffeine': m.caffeine,
    'kcal': m.kcal,
    'takesMilk': m.takesMilk,
    'containsDairy': m.containsDairy,
    'isSeasonal': m.isSeasonal,
    'soldOutAt': m.soldOutAt,
  },
);

RestRepository<Store> storeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/stores',
  fromJson: (j) => Store(
    id: j['id'] as String,
    name: j['name'] as String,
    street: j['street'] as String,
    about: j['about'] as String,
    distanceKm: (j['distanceKm'] as num).toDouble(),
    weekdayHours: (j['weekdayOpens'] as int, j['weekdayCloses'] as int),
    weekendHours: (j['weekendOpens'] as int, j['weekendCloses'] as int),
    queue: j['queue'] as int,
    amenities: _strings(j['amenities']),
    color: j['color'] as int,
    mapX: (j['mapX'] as num).toDouble(),
    mapY: (j['mapY'] as num).toDouble(),
  ),
  toJson: (s) => {
    'id': s.id,
    'name': s.name,
    'street': s.street,
    'about': s.about,
    'distanceKm': s.distanceKm,
    'weekdayOpens': s.weekdayHours.$1,
    'weekdayCloses': s.weekdayHours.$2,
    'weekendOpens': s.weekendHours.$1,
    'weekendCloses': s.weekendHours.$2,
    'queue': s.queue,
    'amenities': s.amenities,
    'color': s.color,
    'mapX': s.mapX,
    'mapY': s.mapY,
  },
);

DrinkConfig configFromJson(Json j) => DrinkConfig(
  size: CupSize.values.byName(j['size'] as String),
  milk: Milk.values.byName(j['milk'] as String),
  syrup: Syrup.values.byName(j['syrup'] as String),
  sugar: j['sugar'] as int,
  extraShots: j['extraShots'] as int,
  decaf: j['decaf'] as bool,
);

Json configToJson(DrinkConfig c) => {
  'size': c.size.name,
  'milk': c.milk.name,
  'syrup': c.syrup.name,
  'sugar': c.sugar,
  'extraShots': c.extraShots,
  'decaf': c.decaf,
};

RestRepository<Usual> usualRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/usuals',
  fromJson: (j) => Usual(
    id: j['id'] as String,
    name: j['name'] as String,
    itemId: j['itemId'] as String,
    config: configFromJson(j['config'] as Json),
  ),
  toJson: (u) => {
    'id': u.id,
    'name': u.name,
    'itemId': u.itemId,
    'config': configToJson(u.config),
  },
);
