import 'package:goalpot/app.dart';
import 'package:goalpot/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'goalpot',
  seed: mockSeed,
  app: (services) => GoalPotApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_rules', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('pots', (t) async {}),
    Shot('pot_detail', (t) => t.open(find.text('Lisbon in spring'))),
    Shot('deposit', (t) async {
      await t.open(find.text('Lisbon in spring'));
      await t.open(find.text('Deposit'));
      await t.enterText(find.byKey(const ValueKey('entry_amount')), '70');
    }),
    Shot('full_pot', (t) => t.open(find.text('Pottery course'))),
    Shot('what_if', (t) async {
      await t.open(find.text('Lisbon in spring'));
      await t.open(find.textContaining('a month gets you there'));
    }),
    Shot('new_pot', (t) async {
      await t.open(find.text('New pot'));
      await t.enterText(find.byKey(const ValueKey('goal_name')), 'Canoe trip');
      await t.enterText(find.byKey(const ValueKey('goal_target')), '900');
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('share_out', (t) => t.open(find.text('Share out money'))),
    Shot('finish_lines', (t) => t.tab(1)),
    Shot('pot_order', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Order of pots'));
    }),
    Shot('autosave', (t) => t.tab(2)),
    Shot('round_up', (t) async {
      await t.tab(2);
      await t.open(find.text('Bought something?'));
      await t.enterText(find.byKey(const ValueKey('purchase_price')), '7.35');
    }),
    Shot('new_rule', (t) async {
      await t.tab(2);
      await t.open(find.text('New rule'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('badges', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('badges earned'));
    }),
    Shot('activity', (t) => t.open(find.byTooltip('Activity'))),
    Shot('news', (t) => t.open(find.byTooltip('News'))),
    Shot('came_true', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Finished pots'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('pots_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
