import 'package:pantrypal/app.dart';
import 'package:pantrypal/data/mock_seed.dart';
import 'package:pantrypal/domain/clock.dart';

import 'support/test_app.dart';

void main() {
  Clock.now = () => DateTime(2026, 12, 16, 9, 30);
  screenTour(
    name: 'pantrypal',
    seed: mockSeed,
    app: (services) => PantryPalApp(services: services),
    shots: [
      Shot('onboarding', (t) async {}, signedIn: false),
      Shot(
        'onboarding_expiry',
        (t) => t.open(find.text('Continue')),
        signedIn: false,
      ),
      Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
      Shot('sign_up', (t) async {
        await t.open(find.text('Skip'));
        await t.open(find.textContaining('Create an account'));
      }, signedIn: false),
      Shot('home', (t) async {}),
      Shot('shelves', (t) => t.tab(1)),
      Shot('shelves_list', (t) async {
        await t.tab(1);
        await t.open(find.byTooltip('Show as list'));
      }),
      Shot('product', (t) async {
        await t.tab(1);
        await t.open(find.text('Greek yoghurt'));
      }),
      Shot('product_batches', (t) async {
        await t.tab(1);
        await t.open(find.text('Greek yoghurt'));
        await t.scrollUntilVisible(
          find.text('History'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }),
      Shot('throw_away', (t) async {
        await t.tab(1);
        await t.open(find.text('Feta'));
        await t.open(find.byTooltip('Options for this stock'));
        await t.open(find.text('Throw away'));
      }),
      Shot('add_food', (t) => t.open(find.byTooltip('Add food'))),
      Shot('product_form', (t) async {
        await t.open(find.byTooltip('Add food'));
        await t.open(find.text('Oat milk'));
      }),
      Shot('shopping', (t) => t.tab(2)),
      Shot('add_to_list', (t) async {
        await t.tab(2);
        await t.open(find.byTooltip('Add to list'));
      }),
      Shot('put_away', (t) async {
        await t.tab(2);
        await t.open(find.text('Whole milk'));
        await t.open(find.text('Penne'));
        await t.open(find.textContaining('Put away'));
      }),
      Shot('insights', (t) => t.tab(3)),
      Shot('history', (t) async {
        await t.tab(3);
        await t.open(find.text('Full history'));
      }),
      Shot('household', (t) => t.tab(4)),
      Shot('ideas', (t) async {
        await t.tab(4);
        await t.open(find.text('Use-it-up ideas'));
      }),
      Shot('idea', (t) async {
        await t.tab(4);
        await t.open(find.text('Use-it-up ideas'));
        await t.open(find.text('Banana pancakes'));
      }),
      Shot('quick_count', (t) async {
        await t.tab(4);
        await t.open(find.text('Quick count'));
        await t.open(find.byTooltip('Decrease').at(3));
      }),
      Shot('storage_places', (t) async {
        await t.tab(4);
        await t.open(find.text('Storage places'));
      }),
      Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
      Shot('settings', (t) async {
        await t.tab(4);
        await t.open(find.byTooltip('Settings'));
      }),
      Shot('shelves_dark', (t) => t.tab(1), mode: ThemeMode.dark),
    ],
  );
}
