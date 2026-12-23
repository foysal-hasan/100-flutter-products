import 'package:coinwise/app.dart';
import 'package:coinwise/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'coinwise',
  seed: mockSeed,
  app: (services) => CoinwiseApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_budgets',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('overview', (t) async {}),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('due', (t) => t.open(find.textContaining('waiting for you'))),
    Shot('new_entry', (t) => t.open(find.text('Add entry'))),
    Shot('activity', (t) => t.tab(1)),
    Shot('filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('entry_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Tern Audio'));
    }),
    Shot('merchant', (t) async {
      await t.tab(1);
      await t.open(find.text('Greenleaf Market'));
      await t.open(find.textContaining('All '));
    }),
    Shot('calendar', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Spending calendar'));
    }),
    Shot('budgets', (t) => t.tab(2)),
    Shot('category', (t) async {
      await t.tab(2);
      await t.open(find.text('Groceries'));
    }),
    Shot('budget_form', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('New budget'));
    }),
    Shot('recurring', (t) async {
      await t.tab(2);
      await t.open(find.text('Recurring'));
    }),
    Shot('recurring_form', (t) async {
      await t.tab(2);
      await t.open(find.text('Recurring'));
      await t.open(find.text('Loft rent'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('accounts', (t) => t.tab(4)),
    Shot('account', (t) async {
      await t.tab(4);
      await t.open(find.text('Harbor card'));
    }),
    Shot('transfer', (t) async {
      await t.tab(4);
      await t.open(find.text('Harbor card'));
      await t.open(find.text('Pay card'));
    }),
    Shot('account_form', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('New account'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('categories', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Categories'));
    }),
    Shot('category_form', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Categories'));
      await t.open(find.text('Dining'));
    }),
    Shot('export', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Export'));
    }),
    Shot('overview_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
