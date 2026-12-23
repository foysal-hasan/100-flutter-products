import 'package:nutrilog/app.dart';
import 'package:nutrilog/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _recipes(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Recipes'));
}

Future<void> _insight(WidgetTester t, String title) async {
  await t.tab(3);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'nutrilog',
  seed: mockSeed,
  app: (services) => NutrilogApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_plan',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('diary', (t) async {}),
    Shot('add_to_dinner', (t) => t.open(find.byTooltip('Add to dinner'))),
    Shot('portion', (t) async {
      await t.open(find.byTooltip('Add to dinner'));
      await t.open(find.text('Brown rice, cooked'));
    }),
    Shot('edit_entry', (t) => t.open(find.text('Blueberries'))),
    Shot('add_exercise', (t) => t.open(find.byTooltip('Add exercise'))),
    Shot('foods', (t) => t.tab(1)),
    Shot('food_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Rolled oats'));
    }),
    Shot('new_food', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Create'));
      await t.open(find.text('New food'));
    }),
    Shot('recipes', _recipes),
    Shot('recipe', (t) async {
      await _recipes(t);
      await t.open(find.text('Lentil coconut curry'));
    }),
    Shot('recipe_editor', (t) async {
      await _recipes(t);
      await t.open(find.text('Lentil coconut curry'));
      await t.open(find.byTooltip('Edit recipe'));
    }),
    Shot('plan', (t) => t.tab(2)),
    Shot('planned_day', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('Breakfast: '));
    }),
    Shot('shopping_list', (t) async {
      await t.tab(2);
      await t.open(find.text('Shopping list'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('nutrients', (t) => _insight(t, 'Fibre, sugar and sodium')),
    Shot('weight', (t) => _insight(t, 'Weight')),
    Shot('targets', (t) => _insight(t, 'Targets')),
    Shot('goal_calculator', (t) async {
      await _insight(t, 'Targets');
      await t.open(find.text('Work it out for me'));
    }),
    Shot('highlights', (t) => t.open(find.byTooltip('Highlights'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('diary_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
