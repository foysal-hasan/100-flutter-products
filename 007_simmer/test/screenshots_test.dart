import 'package:simmer/app.dart';
import 'package:simmer/data/mock_seed.dart';
import 'package:simmer/domain/clock.dart';

import 'support/test_app.dart';

void main() {
  Clock.now = () => DateTime(2026, 12, 16, 18, 40);
  screenTour(
    name: 'simmer',
    seed: mockSeed,
    app: (services) => SimmerApp(services: services),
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
      Shot('today', (t) async {}),
      Shot('recipes', (t) => t.tab(1)),
      Shot('recipe_filters', (t) async {
        await t.tab(1);
        await t.open(find.byTooltip('Filters'));
      }),
      Shot('recipe', (t) async {
        await t.tab(1);
        await t.open(find.text('Coconut Lentil Dal'));
      }),
      Shot('recipe_method', (t) async {
        await t.tab(1);
        await t.open(find.text('Coconut Lentil Dal'));
        await t.scrollUntilVisible(
          find.text('Your notes'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }),
      Shot('plan_sheet', (t) async {
        await t.tab(1);
        await t.open(find.text('Coconut Lentil Dal'));
        await t.open(find.byTooltip('Plan this meal'));
      }),
      Shot('cook_mode', (t) async {
        await t.open(find.text('Start cooking'));
        await t.open(find.text('Start timer'));
        await t.open(find.text('Next step'));
      }),
      Shot('finish', (t) async {
        await t.open(find.text('Start cooking'));
        for (var i = 0; i < 3; i++) {
          await t.open(find.text('Next step'));
        }
        await t.open(find.text('Finish'));
        await t.open(find.byIcon(Icons.star_outline_rounded).last);
      }),
      Shot('plan', (t) => t.tab(2)),
      Shot('pick_recipe', (t) async {
        await t.tab(2);
        await t.open(find.byTooltip('Add a meal on Tomorrow'));
      }),
      Shot('shopping', (t) => t.tab(3)),
      Shot('add_item', (t) async {
        await t.tab(3);
        await t.open(find.byTooltip('Add item'));
      }),
      Shot('kitchen', (t) => t.tab(4)),
      Shot('use_what_i_have', (t) async {
        await t.tab(4);
        await t.open(find.text('Use what I have'));
        await t.open(find.textContaining('Show all'));
        for (final name in ['Aubergine', 'Eggs', 'Feta', 'Leek']) {
          await t.open(find.text(name));
        }
      }),
      Shot('journal', (t) async {
        await t.tab(4);
        await t.open(find.text('Journal'));
      }),
      Shot('cookbooks', (t) async {
        await t.tab(4);
        await t.open(find.text('Cookbooks'));
      }),
      Shot('cookbook', (t) async {
        await t.tab(4);
        await t.open(find.text('Cookbooks'));
        await t.open(find.text('Weeknight rescue'));
      }),
      Shot('recipe_form', (t) async {
        await t.tab(1);
        await t.open(find.text('Saturday Focaccia'));
        await t.open(find.byTooltip('More'));
        await t.open(find.text('Edit'));
      }),
      Shot('staples', (t) async {
        await t.tab(4);
        await t.open(find.text('Staples'));
      }),
      Shot('settings', (t) async {
        await t.tab(4);
        await t.open(find.byTooltip('Settings'));
      }),
      Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
    ],
  );
}
