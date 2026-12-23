import 'package:budgetbee/app.dart';
import 'package:budgetbee/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'budgetbee',
  seed: mockSeed,
  app: (services) => BudgetBeeApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_assign', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('budget', (t) async {}),
    Shot('assign_money', (t) async {
      await t.open(find.text('Ready to assign'));
      await t.tap(find.text('Monthly plan'));
    }),
    Shot('envelope_detail', (t) => t.open(find.text('Groceries'))),
    Shot('overspent_envelope', (t) => t.open(find.text('Dining out'))),
    Shot('move_money', (t) async {
      await t.open(find.text('Dining out'));
      await t.open(find.textContaining('Cover'));
    }),
    Shot('new_envelope', (t) async {
      await t.open(find.text('Manage envelopes'));
      await t.open(find.text('New envelope'));
    }),
    Shot('manage_envelopes', (t) => t.open(find.text('Manage envelopes'))),
    Shot('spending', (t) => t.tab(1)),
    Shot('spending_filter', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('expense_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Harbour Superstore'));
    }),
    Shot('split_expense', (t) async {
      await t.tab(1);
      await t.open(find.text('Harbour Superstore'));
      await t.open(find.byTooltip('Edit expense'));
    }),
    Shot('bills', (t) => t.tab(2)),
    Shot('bill_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Brightwave Electricity'));
    }),
    Shot('new_bill', (t) async {
      await t.tab(2);
      await t.open(find.text('New bill'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('month_review', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('See the review'));
    }),
    Shot('payees', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Payees'));
    }),
    Shot('payee_detail', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Payees'));
      await t.open(find.text('Fern & Field Market'));
    }),
    Shot('income', (t) async {
      await t.open(find.text('Ready to assign'));
      await t.open(find.byTooltip('Income'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('budget_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
