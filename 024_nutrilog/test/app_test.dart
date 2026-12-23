import 'package:nutrilog/app.dart';
import 'package:nutrilog/data/mock_seed.dart';
import 'package:nutrilog/domain/diary.dart';
import 'package:nutrilog/domain/nutrition.dart';
import 'package:nutrilog/domain/profile.dart';
import 'package:nutrilog/domain/recipe.dart';
import 'package:nutrilog/domain/shopping.dart';
import 'package:nutrilog/domain/user_prefs.dart';

import 'support/test_app.dart';

final _today = DateTime(2026, 5, 20);

FoodEntry _entry(
  int day, {
  String name = 'Oats',
  int grams = 100,
  Macros macros = const Macros(protein: 100, carbs: 200, fat: 50),
  String? recipeId,
}) => FoodEntry(
  id: '$day-$name',
  name: name,
  meal: Meal.lunch,
  date: DateTime(2026, 5, day, 12),
  grams: grams,
  macros: macros,
  recipeId: recipeId,
);

const _soup = Recipe(
  id: 'soup',
  name: 'Soup',
  servings: 4,
  minutes: 20,
  ingredients: [
    Ingredient(
      foodId: 'a',
      name: 'Lentils',
      grams: 300,
      per100g: Macros(protein: 8, carbs: 20),
    ),
    Ingredient(
      foodId: 'b',
      name: 'Carrots',
      grams: 100,
      per100g: Macros(carbs: 10),
    ),
  ],
);

Future<void> _pump(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'nutrilog',
  seed: mockSeed,
  app: (s) => NutrilogApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'nutrilog',
    seed: mockSeed,
    app: (s) => NutrilogApp(services: s),
  );

  group('nutrition', () {
    test('calories follow the Atwater factors', () {
      expect(const Macros(protein: 10, carbs: 20, fat: 5).calories, 165);
      expect(EnergyUnit.kJ.format(100), '418 kJ');
    });

    test('changing the portion rescales macros', () {
      final entry = _entry(1, grams: 50, macros: const Macros(protein: 6));
      expect(entry.withGrams(100).macros.protein, 12);
      final quick = _entry(1, grams: 0, macros: const Macros(protein: 6));
      expect(quick.withGrams(100).macros.protein, 6);
    });

    test('impossible labels are rejected', () {
      expect(
        const Macros(protein: 60, carbs: 30, fat: 20).problemPer100g,
        isNotNull,
      );
      expect(const Macros(carbs: 10, sugar: 12).problemPer100g, isNotNull);
      expect(
        const Macros(carbs: 10, sugar: 8, fiber: 2).problemPer100g,
        isNull,
      );
    });
  });

  test('eating back exercise is optional for an on-target day', () {
    Diary diary(double carbs) => Diary(
      entries: [_entry(20, macros: Macros(carbs: carbs))],
      targets: [
        Targets(from: DateTime(2026), macros: const Macros(carbs: 500)),
      ],
      workouts: [
        Workout(
          id: 'w',
          name: 'Running',
          minutes: 30,
          calories: 400,
          date: _today,
        ),
      ],
    );
    expect(diary(440).onTarget(_today), isFalse);
    expect(diary(460).onTarget(_today), isTrue);
    expect(diary(650).onTarget(_today), isTrue);
    expect(diary(680).onTarget(_today), isFalse);
  });

  test('recipes scale from the whole pot to a portion', () {
    expect(_soup.servingGrams, 100);
    expect(_soup.perServing.protein, 6);
    final log = _soup.log(
      id: 'x',
      date: _today,
      meal: Meal.dinner,
      portions: 1.5,
    );
    expect(log.grams, 150);
    expect(log.macros.protein, 9);
    expect(Recipe.problem('Soup', const []), isNotNull);
  });

  group('diary', () {
    Targets target(int day, double protein) => Targets(
      from: DateTime(2026, 5, day),
      macros: Macros(protein: protein),
    );

    test('past days keep the targets they had', () {
      final diary = Diary(
        entries: const [],
        targets: [target(15, 200), target(1, 100)],
      );
      expect(diary.targetOn(DateTime(2026, 5, 14)).protein, 100);
      expect(diary.targetOn(DateTime(2026, 5, 15)).protein, 200);
      expect(diary.targetOn(DateTime(2026, 4)).protein, 100);
    });

    test('exercise raises the budget only when counted', () {
      final run = Workout(
        id: 'w',
        name: 'Running',
        minutes: 30,
        calories: 300,
        date: _today,
      );
      Diary diary({required bool count}) => Diary(
        entries: [_entry(20)],
        targets: [target(1, 500)],
        workouts: [run],
        countExercise: count,
      );
      expect(diary(count: true).budgetOn(_today), 2300);
      expect(diary(count: false).budgetOn(_today), 2000);
      expect(diary(count: true).leftOn(_today), 650);
    });

    test('streak allows an empty today and averages skip empty days', () {
      final diary = Diary(
        entries: [_entry(19), _entry(18), _entry(16)],
        targets: const [],
      );
      expect(diary.loggingStreak(_today), 2);
      expect(diary.average(7, _today).protein, 100);
    });
  });

  group('shopping list', () {
    List<ShoppingItem> list({
      required List<FoodEntry> entries,
      List<ShoppingMark> marks = const [],
    }) => shoppingList(
      entries: entries,
      recipes: const [_soup],
      foods: const [],
      marks: marks,
      today: _today,
    );

    test('splits recipes, adds equal foods and ignores today', () {
      final items = list(
        entries: [
          _entry(20, name: 'Lentils', grams: 999),
          _entry(21, name: 'Soup', grams: 200, recipeId: 'soup'),
          _entry(22, name: 'Lentils', grams: 50),
          _entry(28, name: 'Too late'),
        ],
      );
      expect(
        {for (final i in items) i.name: i.grams},
        {'Lentils': 200, 'Carrots': 50},
      );
    });

    test('planning more reopens a ticked item with the difference', () {
      final bought = ShoppingMark(
        id: shoppingId('Lentils'),
        name: 'Lentils',
        grams: 100,
        done: true,
      );
      final same = list(
        entries: [_entry(21, name: 'Lentils')],
        marks: [bought],
      );
      expect(same.single.done, isTrue);
      final more = list(
        entries: [_entry(21, name: 'Lentils', grams: 250)],
        marks: [bought],
      );
      expect((more.single.done, more.single.grams), (false, 150));
    });
  });

  group('profile', () {
    test('estimates maintenance with Mifflin-St Jeor', () {
      const profile = BodyProfile(
        sex: Sex.male,
        age: 30,
        heightCm: 180,
        weightKg: 80,
        activity: ActivityLevel.sitting,
        pace: Pace.keep,
      );
      expect(profile.resting, 1780);
      expect(profile.maintenance, 2136);
      expect(profile.targets.protein, 128);
    });

    test('never goes below the safety floor', () {
      const small = BodyProfile(
        age: 60,
        heightCm: 150,
        weightKg: 45,
        activity: ActivityLevel.sitting,
        pace: Pace.loseFast,
      );
      expect(small.limited, isTrue);
      expect(small.calories, 1200);
    });

    test('smoothing dampens a single heavy day', () {
      final trend = smoothWeights([
        WeighIn(date: DateTime(2026, 5, 3), kg: 73),
        WeighIn(date: DateTime(2026, 5), kg: 70),
      ]);
      expect(trend.last, closeTo(70.9, 0.001));
    });
  });

  testWidgets('searching and logging a food reaches the diary', (tester) async {
    await _pump(tester);
    await tester.open(find.byTooltip('Add to breakfast'));
    await tester.enterText(find.byType(TextField).last, 'avocado');
    await settle(tester);
    await tester.tap(find.text('Avocado'));
    await settle(tester);
    await tester.open(find.widgetWithText(FilledButton, 'Add to breakfast'));
    expect(find.text('Avocado', skipOffstage: false), findsWidgets);
    expect(find.text('Avocado added to breakfast'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('clearing a meal can be undone', (tester) async {
    await _pump(tester);
    await tester.open(find.byTooltip('Breakfast options'));
    await tester.tap(find.text('Clear'));
    await settle(tester);
    expect(find.text('Blueberries', skipOffstage: false), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Blueberries', skipOffstage: false), findsOneWidget);
    await _close(tester);
  });

  testWidgets('ticking an ingredient moves it into the bag', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Plan'));
    await settle(tester);
    await tester.open(find.text('Shopping list'));
    await tester.open(find.text('Eggs'));
    final eggs = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'Eggs', skipOffstage: false),
    );
    expect(eggs.value, isTrue);
    await _close(tester);
  });
}
