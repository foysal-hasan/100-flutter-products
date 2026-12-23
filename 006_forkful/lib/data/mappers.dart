import 'package:forkful/core/core.dart';

import '../domain/restaurant.dart';
import '../domain/review.dart';

List<Json> _maps(Object? value) => (value! as List<dynamic>).cast<Json>();

RestRepository<Restaurant> restaurantRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/restaurants',
      fromJson: _restaurantFromJson,
      toJson: _restaurantToJson,
    );

Restaurant _restaurantFromJson(Json j) => Restaurant(
  id: j['id'] as String,
  name: j['name'] as String,
  cuisine: j['cuisine'] as String,
  about: j['about'] as String,
  street: j['street'] as String,
  rating: (j['rating'] as num).toDouble(),
  ratingCount: j['ratingCount'] as int,
  minutes: j['minutes'] as int,
  distanceKm: (j['distanceKm'] as num).toDouble(),
  priceTier: j['priceTier'] as int,
  deliveryFee: j['deliveryFee'] as int,
  minOrder: j['minOrder'] as int,
  opensAt: j['opensAt'] as int,
  closesAt: j['closesAt'] as int,
  color: j['color'] as int,
  favourite: j['favourite'] as bool,
  menu: _maps(j['menu']).map(_dishFromJson).toList(),
);

Json _restaurantToJson(Restaurant r) => {
  'id': r.id,
  'name': r.name,
  'cuisine': r.cuisine,
  'about': r.about,
  'street': r.street,
  'rating': r.rating,
  'ratingCount': r.ratingCount,
  'minutes': r.minutes,
  'distanceKm': r.distanceKm,
  'priceTier': r.priceTier,
  'deliveryFee': r.deliveryFee,
  'minOrder': r.minOrder,
  'opensAt': r.opensAt,
  'closesAt': r.closesAt,
  'color': r.color,
  'favourite': r.favourite,
  'menu': r.menu.map(_dishToJson).toList(),
};

Dish _dishFromJson(Json d) => Dish(
  id: d['id'] as String,
  name: d['name'] as String,
  description: d['description'] as String,
  price: d['price'] as int,
  section: d['section'] as String,
  art: d['art'] as String,
  kcal: d['kcal'] as int,
  diets: [
    for (final name in d['diets'] as List<dynamic>)
      Diet.values.byName(name as String),
  ],
  popular: d['popular'] as bool,
  soldOut: d['soldOut'] as bool,
  groups: [
    for (final g in _maps(d['groups']))
      OptionGroup(
        id: g['id'] as String,
        name: g['name'] as String,
        min: g['min'] as int,
        max: g['max'] as int,
        options: [
          for (final o in _maps(g['options']))
            DishOption(
              id: o['id'] as String,
              name: o['name'] as String,
              price: o['price'] as int,
            ),
        ],
      ),
  ],
);

Json _dishToJson(Dish d) => {
  'id': d.id,
  'name': d.name,
  'description': d.description,
  'price': d.price,
  'section': d.section,
  'art': d.art,
  'kcal': d.kcal,
  'diets': [for (final diet in d.diets) diet.name],
  'popular': d.popular,
  'soldOut': d.soldOut,
  'groups': [
    for (final g in d.groups)
      {
        'id': g.id,
        'name': g.name,
        'min': g.min,
        'max': g.max,
        'options': [
          for (final o in g.options)
            {'id': o.id, 'name': o.name, 'price': o.price},
        ],
      },
  ],
};

RestRepository<Review> reviewRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/reviews',
  fromJson: (j) => Review(
    id: j['id'] as String,
    restaurantId: j['restaurantId'] as String,
    orderId: j['orderId'] as String?,
    author: j['author'] as String,
    stars: j['stars'] as int,
    comment: j['comment'] as String,
    tags: (j['tags'] as List<dynamic>).cast<String>(),
    createdAt: DateTime.parse(j['createdAt'] as String),
  ),
  toJson: (r) => {
    'id': r.id,
    'restaurantId': r.restaurantId,
    'orderId': r.orderId,
    'author': r.author,
    'stars': r.stars,
    'comment': r.comment,
    'tags': r.tags,
    'createdAt': r.createdAt.toIso8601String(),
  },
);
