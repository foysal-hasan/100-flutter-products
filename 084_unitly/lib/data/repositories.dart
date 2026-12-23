import 'package:unitly/core/core.dart';

import '../domain/catalog.dart';
import '../domain/kitchen.dart';
import '../domain/records.dart';
import '../domain/units.dart';

UnitCategory _category(Json j) =>
    UnitCategory.values.byName(j['category'] as String);

RestRepository<Favourite> favouriteRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/favourites',
  fromJson: (j) => Favourite(
    id: j['id'] as String,
    category: _category(j),
    from: j['from'] as String,
    to: j['to'] as String,
  ),
  toJson: (f) => {
    'id': f.id,
    'category': f.category.name,
    'from': f.from,
    'to': f.to,
  },
);

RestRepository<Conversion> conversionRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/conversions',
      fromJson: (j) => Conversion(
        id: j['id'] as String,
        category: _category(j),
        from: j['from'] as String,
        to: j['to'] as String,
        value: (j['value'] as num).toDouble(),
        createdAt: DateTime.parse(j['createdAt'] as String),
        note: j['note'] as String? ?? '',
      ),
      toJson: (c) => {
        'id': c.id,
        'category': c.category.name,
        'from': c.from,
        'to': c.to,
        'value': c.value,
        'createdAt': c.createdAt.toIso8601String(),
        'note': c.note,
      },
    );

RestRepository<CustomUnit> customUnitRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/units',
      fromJson: (j) => CustomUnit(
        id: j['id'] as String,
        category: _category(j),
        name: j['name'] as String,
        symbol: j['symbol'] as String,
        amount: (j['amount'] as num).toDouble(),
        of: j['of'] as String,
      ),
      toJson: (u) => {
        'id': u.id,
        'category': u.category.name,
        'name': u.name,
        'symbol': u.symbol,
        'amount': u.amount,
        'of': u.of,
      },
    );

RestRepository<Project> projectRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/projects',
  fromJson: (j) => Project(
    id: j['id'] as String,
    name: j['name'] as String,
    category: _category(j),
    target: j['target'] as String,
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    items: [
      for (final i in (j['items'] as List<dynamic>).cast<Json>())
        Measurement(
          id: i['id'] as String,
          name: i['name'] as String,
          value: (i['value'] as num).toDouble(),
          unit: i['unit'] as String,
          quantity: (i['quantity'] as num).toInt(),
        ),
    ],
  ),
  toJson: (p) => {
    'id': p.id,
    'name': p.name,
    'category': p.category.name,
    'target': p.target,
    'updatedAt': p.updatedAt.toIso8601String(),
    'items': [
      for (final i in p.items)
        {
          'id': i.id,
          'name': i.name,
          'value': i.value,
          'unit': i.unit,
          'quantity': i.quantity,
        },
    ],
  },
);

RestRepository<Recipe> recipeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/recipes',
  fromJson: (j) => Recipe(
    id: j['id'] as String,
    name: j['name'] as String,
    servings: (j['servings'] as num).toInt(),
    ovenCelsius: (j['ovenCelsius'] as num?)?.toInt(),
    lines: [
      for (final l in (j['lines'] as List<dynamic>).cast<Json>())
        RecipeLine(
          name: l['name'] as String,
          amount: (l['amount'] as num).toDouble(),
          unit: l['unit'] as String,
          ingredient: Ingredient.values.asNameMap()[l['ingredient']],
        ),
    ],
  ),
  toJson: (r) => {
    'id': r.id,
    'name': r.name,
    'servings': r.servings,
    'ovenCelsius': r.ovenCelsius,
    'lines': [
      for (final l in r.lines)
        {
          'name': l.name,
          'amount': l.amount,
          'unit': l.unit,
          'ingredient': l.ingredient?.name,
        },
    ],
  },
);
