import 'package:flutter_test/flutter_test.dart';
import 'package:simmer/domain/cook_entry.dart';
import 'package:simmer/domain/kitchen_match.dart';
import 'package:simmer/domain/kitchen_timer.dart';
import 'package:simmer/domain/meal_plan.dart';
import 'package:simmer/domain/measure.dart';
import 'package:simmer/domain/recipe.dart';
import 'package:simmer/domain/recipe_filter.dart';
import 'package:simmer/domain/shopping.dart';

Recipe _recipe(
  String id,
  List<Ingredient> ingredients, {
  int minutes = 20,
  List<String> tags = const [],
}) => Recipe(
  id: id,
  title: 'Recipe $id',
  summary: '',
  category: 'Dinner',
  minutes: minutes,
  servings: 2,
  difficulty: 'Easy',
  color: 0,
  art: 'plate',
  tags: tags,
  favourite: false,
  isMine: false,
  ingredients: ingredients,
  steps: const [],
);

const _onion = Ingredient(name: 'Onion', amount: 1, unit: '');
const _stock = Ingredient(name: 'Stock', amount: 500, unit: 'ml');
const _oil = Ingredient(name: 'Olive oil', amount: 2, unit: 'tbsp');

CookEntry _cook(DateTime at, {String recipe = 'a', int rating = 0}) =>
    CookEntry(
      id: '$at',
      recipeId: recipe,
      title: '',
      cookedAt: at,
      servings: 2,
      rating: rating,
      note: '',
    );

void main() {
  group('measures', () {
    test('formats kitchen fractions', () {
      expect(formatAmount(0.5), '½');
      expect(formatAmount(2.25), '2¼');
      expect(formatAmount(12.4), '12');
      expect(formatAmount(0.01), '¼');
    });

    test('scales and switches to larger units', () {
      const flour = Ingredient(name: 'Flour', amount: 250, unit: 'g');
      expect(flour.quantityFor(4, 2), '500 g');
      expect(flour.quantityFor(10, 2), '1.25 kg');
      expect(flour.quantityFor(4, 0), 'to taste');
      expect(flour.quantityFor(2, 2, MeasureSystem.us), '8¾ oz');
    });

    test('converts metric volume to cups and spoons', () {
      expect(formatQuantity(480, 'ml', MeasureSystem.us), '2 cups');
      expect(formatQuantity(15, 'ml', MeasureSystem.us), '1 tbsp');
      expect(formatQuantity(1, 'tbsp', MeasureSystem.us), '1 tbsp');
    });

    test('adds only compatible units', () {
      expect(addQuantities(500, 'g', 1, 'kg'), 1500);
      expect(addQuantities(1, 'l', 500, 'ml'), 1.5);
      expect(addQuantities(1, 'cup', 100, 'g'), isNull);
      expect(addQuantities(1, '', 2, ''), 3);
    });
  });

  group('shopping', () {
    var next = 0;
    String id() => 'n${next++}';

    test('merges across recipes, scales and skips staples', () {
      final changes = addToShopping(
        list: const [],
        recipes: [
          (_recipe('a', const [_onion, _stock, _oil]), 4),
          (
            _recipe('b', const [
              _onion,
              Ingredient(name: 'stock', amount: 1, unit: 'l'),
            ]),
            2,
          ),
        ],
        staples: const {'olive oil'},
        newId: id,
      );
      expect(changes.added.map((i) => (i.name, i.amount)), [
        ('Onion', 3),
        ('Stock', 2000),
      ]);
      expect(changes.added.first.recipes, ['Recipe a', 'Recipe b']);
    });

    test('tops up open items but not bought ones', () {
      ShoppingItem item(String id, {required bool checked}) => ShoppingItem(
        id: id,
        name: 'Onion',
        amount: 2,
        unit: '',
        aisle: Aisle.produce,
        checked: checked,
      );
      final recipes = [
        (_recipe('a', const [_onion]), 2),
      ];
      final open = addToShopping(
        list: [item('x', checked: false)],
        recipes: recipes,
        newId: id,
      );
      expect(open.updated.single.amount, 3);
      final bought = addToShopping(
        list: [item('x', checked: true)],
        recipes: recipes,
        newId: id,
      );
      expect(bought.updated, isEmpty);
      expect(bought.added.single.amount, 1);
    });
  });

  group('plan', () {
    test('week follows the chosen first day and crosses years', () {
      final day = DateTime(2027, 1, 2);
      expect(weekOf(day).first, DateTime(2026, 12, 28));
      expect(
        weekOf(day, firstWeekday: DateTime.sunday).first,
        DateTime(2026, 12, 27),
      );
      expect(weekOf(DateTime(2026, 12, 28)).first, DateTime(2026, 12, 28));
    });

    test('repeating a week keeps existing meals', () {
      PlannedMeal meal(String id, int day, MealSlot slot) => PlannedMeal(
        id: id,
        date: DateTime(2026, 12, day),
        slot: slot,
        recipeId: id,
        servings: 2,
        cooked: true,
      );
      final copies = repeatLastWeek(
        [
          meal('a', 7, MealSlot.dinner),
          meal('b', 8, MealSlot.dinner),
          meal('c', 15, MealSlot.dinner),
        ],
        DateTime(2026, 12, 14),
        () => 'new',
      );
      expect(copies.single.recipeId, 'a');
      expect(copies.single.date, DateTime(2026, 12, 14));
      expect(copies.single.cooked, isFalse);
    });
  });

  test('kitchen match ranks by what is missing', () {
    final matches = matchKitchen(
      [
        _recipe('a', const [_onion, _stock]),
        _recipe('b', const [_onion, _oil]),
        _recipe('c', const [_stock]),
      ],
      {'onion'},
      {'Olive oil'},
    );
    expect(matches.map((m) => m.recipe.id), ['b', 'a']);
    expect(matches.first.isReady, isTrue);
    expect(matches.last.missing.single.name, 'Stock');
    expect(matches.last.score, 0.5);
  });

  test('week streak tolerates the running week', () {
    final wednesday = DateTime(2026, 12, 16);
    final stats = CookingStats.from([
      _cook(DateTime(2026, 12, 13, 20), rating: 5),
      _cook(DateTime(2026, 12, 7), rating: 4),
      _cook(DateTime(2026, 12, 3)),
      _cook(DateTime(2026, 11, 18)),
    ], wednesday);
    expect(stats.thisWeek, 0);
    expect(stats.weekStreak, 2);
    expect(stats.averageRating, 4.5);
    expect(stats.weeks.last.$1, DateTime(2026, 12, 14));
    expect(stats.timesCooked['a'], 4);
  });

  test('timer pauses, resumes, extends and finishes', () {
    final start = DateTime(2026);
    DateTime at(int seconds) => start.add(Duration(seconds: seconds));
    const timer = KitchenTimer(
      id: 't',
      label: '',
      length: Duration(minutes: 1),
    );
    final paused = timer.start(start).pause(at(20));
    expect(paused.leftAt(at(500)).inSeconds, 40);
    final resumed = paused.start(at(500));
    expect(resumed.isDoneAt(at(539)), isFalse);
    expect(resumed.isDoneAt(at(540)), isTrue);
    expect(resumed.extend(at(600)).leftAt(at(600)).inSeconds, 60);
    expect(resumed.start(at(600)).leftAt(at(600)).inSeconds, 60);
  });

  test('steps know their ingredients', () {
    final recipe = _recipe('a', const [_onion, _stock]);
    const step = CookStep(text: 'Soften the onions in a pan.');
    expect(recipe.ingredientsIn(step), [_onion]);
  });

  test('filter combines tags, time and sort', () {
    final slow = _recipe('a', const [_onion], minutes: 50, tags: ['Vegan']);
    final fast = _recipe('b', const [_onion], minutes: 10, tags: ['Vegan']);
    final meat = _recipe('c', const [_stock]);
    const filter = RecipeFilter(tags: {'Vegan'}, sort: RecipeSort.quickest);
    expect(filter.apply([slow, fast, meat]), [fast, slow]);
    expect(filter.copyWith(maxMinutes: () => 30).apply([slow, fast]), [fast]);
    expect(const RecipeFilter(query: 'stock').apply([slow, meat]), [meat]);
  });
}
