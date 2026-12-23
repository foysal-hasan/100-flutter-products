import 'package:splitly/app.dart';
import 'package:splitly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _lisbon(WidgetTester t) =>
    t.open(find.text('Lisbon long weekend'));

void main() => screenTour(
  name: 'splitly',
  seed: mockSeed,
  app: (services) => SplitlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_simplify',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('groups', (t) async {}),
    Shot('group', _lisbon),
    Shot('group_balances', (t) async {
      await _lisbon(t);
      await t.open(find.text('Balances'));
    }),
    Shot('group_stats', (t) async {
      await _lisbon(t);
      await t.open(find.text('Stats'));
    }),
    Shot('expense', (t) async {
      await _lisbon(t);
      await t.open(find.text('Seafood dinner'));
    }),
    Shot('new_expense', (t) async {
      await _lisbon(t);
      await t.open(find.text('Add expense'));
      await t.enterText(find.byKey(const ValueKey('amount')), '48.60');
      await t.enterText(find.byKey(const ValueKey('title')), 'Boat tour');
      await t.pump();
    }),
    Shot('split_percent', (t) async {
      await t.open(find.text('Maple Street flat'));
      await t.open(find.text('Rent top-up'));
      await t.open(find.byTooltip('Edit expense'));
      await t.open(find.text('Split'));
    }),
    Shot('split_items', (t) async {
      await _lisbon(t);
      await t.open(find.text('Seafood dinner'));
      await t.open(find.byTooltip('Edit expense'));
      await t.open(find.text('Split'));
    }),
    Shot('payers', (t) async {
      await _lisbon(t);
      await t.open(find.text('Apartment in Alfama'));
      await t.open(find.byTooltip('Edit expense'));
      await t.open(find.text('Paid by'));
    }),
    Shot('settle_up', (t) async {
      await _lisbon(t);
      await t.open(find.text('Settle up'));
    }),
    Shot('settled', (t) async {
      await _lisbon(t);
      await t.open(find.text('Settle up'));
      await t.open(find.text('Record payment'));
    }),
    Shot('payment', (t) async {
      await t.open(find.text('Friday football'));
      await t.open(find.text('Dev paid you'));
    }),
    Shot('repeating', (t) async {
      await t.open(find.text('Friday football'));
      await t.open(find.byTooltip('More'));
      await t.open(find.text('Repeating expenses'));
    }),
    Shot('new_group', (t) => t.open(find.byTooltip('New group'))),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search expenses'));
      await t.enterText(find.byType(TextField), 'groceries');
    }),
    Shot('friends', (t) => t.tab(1)),
    Shot('friend', (t) async {
      await t.tab(1);
      await t.open(find.text('Elin Strand'));
    }),
    Shot('activity', (t) => t.tab(2)),
    Shot('insights', (t) => t.tab(3)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('groups_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
