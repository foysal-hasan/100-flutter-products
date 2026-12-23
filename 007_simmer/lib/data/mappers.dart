import 'package:simmer/core/core.dart';

import '../domain/cook_entry.dart';
import '../domain/cookbook.dart';
import '../domain/meal_plan.dart';
import '../domain/recipe.dart';
import '../domain/shopping.dart';

List<String> _strings(Object? value) =>
    (value! as List<dynamic>).cast<String>();

List<Json> _maps(Object? value) => (value! as List<dynamic>).cast<Json>();

RestRepository<Recipe> recipeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/recipes',
  fromJson: (j) => Recipe(
    id: j['id'] as String,
    title: j['title'] as String,
    summary: j['summary'] as String,
    category: j['category'] as String,
    minutes: j['minutes'] as int,
    servings: j['servings'] as int,
    difficulty: j['difficulty'] as String,
    color: j['color'] as int,
    art: j['art'] as String,
    tags: _strings(j['tags']),
    favourite: j['favourite'] as bool,
    isMine: j['isMine'] as bool,
    notes: j['notes'] as String,
    ingredients: [
      for (final i in _maps(j['ingredients']))
        Ingredient(
          name: i['name'] as String,
          amount: (i['amount'] as num).toDouble(),
          unit: i['unit'] as String,
          aisle: Aisle.values.byName(i['aisle'] as String),
        ),
    ],
    steps: [
      for (final s in _maps(j['steps']))
        CookStep(text: s['text'] as String, minutes: s['minutes'] as int),
    ],
  ),
  toJson: (r) => {
    'id': r.id,
    'title': r.title,
    'summary': r.summary,
    'category': r.category,
    'minutes': r.minutes,
    'servings': r.servings,
    'difficulty': r.difficulty,
    'color': r.color,
    'art': r.art,
    'tags': r.tags,
    'favourite': r.favourite,
    'isMine': r.isMine,
    'notes': r.notes,
    'ingredients': [
      for (final i in r.ingredients)
        {
          'name': i.name,
          'amount': i.amount,
          'unit': i.unit,
          'aisle': i.aisle.name,
        },
    ],
    'steps': [
      for (final s in r.steps) {'text': s.text, 'minutes': s.minutes},
    ],
  },
);

RestRepository<PlannedMeal> mealRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/meals',
  fromJson: (j) => PlannedMeal(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    slot: MealSlot.values.byName(j['slot'] as String),
    recipeId: j['recipeId'] as String,
    servings: j['servings'] as int,
    cooked: j['cooked'] as bool,
  ),
  toJson: (m) => {
    'id': m.id,
    'date': m.date.toIso8601String(),
    'slot': m.slot.name,
    'recipeId': m.recipeId,
    'servings': m.servings,
    'cooked': m.cooked,
  },
);

RestRepository<ShoppingItem> shoppingRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/shopping',
      fromJson: (j) => ShoppingItem(
        id: j['id'] as String,
        name: j['name'] as String,
        amount: (j['amount'] as num).toDouble(),
        unit: j['unit'] as String,
        aisle: Aisle.values.byName(j['aisle'] as String),
        checked: j['checked'] as bool,
        recipes: _strings(j['recipes']),
      ),
      toJson: (i) => {
        'id': i.id,
        'name': i.name,
        'amount': i.amount,
        'unit': i.unit,
        'aisle': i.aisle.name,
        'checked': i.checked,
        'recipes': i.recipes,
      },
    );

RestRepository<CookEntry> journalRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/journal',
  fromJson: (j) => CookEntry(
    id: j['id'] as String,
    recipeId: j['recipeId'] as String,
    title: j['title'] as String,
    cookedAt: DateTime.parse(j['cookedAt'] as String),
    servings: j['servings'] as int,
    rating: j['rating'] as int,
    note: j['note'] as String,
  ),
  toJson: (e) => {
    'id': e.id,
    'recipeId': e.recipeId,
    'title': e.title,
    'cookedAt': e.cookedAt.toIso8601String(),
    'servings': e.servings,
    'rating': e.rating,
    'note': e.note,
  },
);

RestRepository<Cookbook> cookbookRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/cookbooks',
  fromJson: (j) => Cookbook(
    id: j['id'] as String,
    name: j['name'] as String,
    color: j['color'] as int,
    recipeIds: _strings(j['recipeIds']),
  ),
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'color': c.color,
    'recipeIds': c.recipeIds,
  },
);
