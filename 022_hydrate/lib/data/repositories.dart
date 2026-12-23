import 'package:hydrate/core/core.dart';

import '../domain/hydration.dart';

RestRepository<Drink> drinkRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/drinks',
  fromJson: (json) => Drink(
    id: json['id'] as String,
    beverageId: json['beverageId'] as String,
    millilitres: json['ml'] as int,
    at: DateTime.parse(json['at'] as String),
  ),
  toJson: (d) => {
    'id': d.id,
    'beverageId': d.beverageId,
    'ml': d.millilitres,
    'at': d.at.toIso8601String(),
  },
);

RestRepository<Beverage> beverageRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/beverages',
  fromJson: (json) => Beverage(
    id: json['id'] as String,
    name: json['name'] as String,
    factor: (json['factor'] as num).toDouble(),
    icon: json['icon'] as String,
    color: json['color'] as int,
    caffeine: (json['caffeine'] as num? ?? 0).toDouble(),
    sugar: (json['sugar'] as num? ?? 0).toDouble(),
    custom: json['custom'] as bool? ?? false,
    archived: json['archived'] as bool? ?? false,
  ),
  toJson: (b) => {
    'id': b.id,
    'name': b.name,
    'factor': b.factor,
    'icon': b.icon,
    'color': b.color,
    'caffeine': b.caffeine,
    'sugar': b.sugar,
    'custom': b.custom,
    'archived': b.archived,
  },
);

RestRepository<Cup> cupRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/cups',
  fromJson: (json) => Cup(
    id: json['id'] as String,
    name: json['name'] as String,
    millilitres: json['ml'] as int,
    beverageId: json['beverageId'] as String,
  ),
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'ml': c.millilitres,
    'beverageId': c.beverageId,
  },
);

RestRepository<GoalChange> goalRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/goals',
  fromJson: (json) => GoalChange(
    from: DateTime.parse(json['from'] as String),
    millilitres: json['ml'] as int,
  ),
  toJson: (g) => {
    'id': g.id,
    'from': g.from.toIso8601String(),
    'ml': g.millilitres,
  },
);

RestRepository<DayBoost> boostRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/boosts',
  fromJson: (json) => DayBoost(
    day: DateTime.parse(json['day'] as String),
    activeMinutes: json['activeMinutes'] as int? ?? 0,
    hot: json['hot'] as bool? ?? false,
    unwell: json['unwell'] as bool? ?? false,
  ),
  toJson: (b) => {
    'id': b.id,
    'day': b.day.toIso8601String(),
    'activeMinutes': b.activeMinutes,
    'hot': b.hot,
    'unwell': b.unwell,
  },
);
