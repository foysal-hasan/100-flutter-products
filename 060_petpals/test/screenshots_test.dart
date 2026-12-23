import 'package:petpals/app.dart';
import 'package:petpals/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'petpals',
  seed: mockSeed,
  app: (services) => PetPalsApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('adopt', (t) async {}),
    Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
    Shot('pet', (t) => t.open(find.text('Biscuit'))),
    Shot('apply', (t) async {
      // Two applications may be open at once, so one has to make room first.
      await t.tab(1);
      await t.open(find.text('Juno'));
      await t.open(find.text('Withdraw'));
      await t.open(find.text('Withdraw').last);
      await t.pageBack();
      await settle(t);
      await t.tab(0);
      await t.open(find.text('Biscuit'));
      await t.open(find.text('Apply for Biscuit'));
      final reason = find.widgetWithText(
        TextFormField,
        'Why Biscuit? What does a normal day look like?',
      );
      await t.ensureVisible(reason);
      await t.enterText(
        reason,
        'We work from home, walk twice a day and have a fenced garden.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(t);
      await t.open(find.byType(Checkbox));
    }),
    Shot('compare', (t) async {
      await t.open(find.byTooltip('Show favourites'));
      await t.open(find.text('Compare your favourites side by side'));
    }),
    Shot('your_home', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Your home'));
    }),
    Shot('shelter', (t) async {
      await t.open(find.text('Biscuit'));
      await t.open(find.text('Harrow Lane Shelter'));
    }),
    Shot('applications', (t) => t.tab(1)),
    Shot('choose_visit', (t) async {
      await t.tab(1);
      await t.open(find.text('Juno'));
      await t.open(find.text('Choose a visit time'));
    }),
    Shot('welcome_home', (t) async {
      await t.tab(1);
      await t.open(find.text('Olive'));
      await t.open(find.text('Bring Olive home'));
    }),
    Shot('my_pets', (t) => t.tab(2)),
    Shot('care_plan', (t) async {
      await t.tab(2);
      await t.open(find.text('Waffles'));
    }),
    Shot('reminder', (t) async {
      await t.tab(2);
      await t.open(find.text('Waffles'));
      await t.open(find.text('Add reminder'));
    }),
    Shot('records', (t) async {
      await t.tab(2);
      await t.open(find.text('Waffles'));
      await t.open(find.text('Records'));
    }),
    Shot('weight', (t) async {
      await t.tab(2);
      await t.open(find.text('Waffles'));
      await t.open(find.text('Weight'));
    }),
    Shot('passport', (t) async {
      await t.tab(2);
      await t.open(find.text('Waffles'));
      await t.open(find.byTooltip('Pet passport'));
    }),
    Shot('expenses', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Expenses'));
    }),
    Shot('edit_pet', (t) async {
      await t.tab(2);
      await t.open(find.text('Waffles'));
      await t.open(find.byTooltip('Edit pet'));
    }),
    Shot('nearby', (t) => t.tab(3)),
    Shot('alert', (t) async {
      await t.tab(3);
      await t.open(find.text('Rusty, brown terrier'));
    }),
    Shot('neighbour', (t) async {
      await t.tab(3);
      await t.open(find.text('Rusty, brown terrier'));
      await t.open(find.text('Nina Farrell'));
    }),
    Shot('new_alert', (t) async {
      await t.tab(3);
      await t.open(find.text('New alert'));
    }),
    Shot('inbox', (t) => t.tab(4)),
    Shot('settings', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('muted_and_blocked', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Muted and blocked'));
    }),
    Shot('adopt_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
