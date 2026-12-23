import 'package:invoicely/app.dart';
import 'package:invoicely/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'invoicely',
  seed: mockSeed,
  app: (services) => InvoicelyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_time', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('invoices', (t) => t.tab(1)),
    Shot('invoice_paid', (t) async {
      await t.tab(1);
      await t.open(find.text('Papermoon Books'));
    }),
    Shot('invoice_part_paid', (t) async {
      await t.tab(1);
      await t.open(find.text('Saltmeadow Foods'));
    }),
    Shot('add_payment', (t) async {
      await t.tab(1);
      await t.open(find.text('Saltmeadow Foods'));
      await t.open(find.text('Add payment'));
    }),
    Shot('payment_reminder', (t) async {
      await t.tab(1);
      await t.open(find.text('Harbour Coffee Co'));
      await t.open(find.text('Remind'));
    }),
    Shot('new_invoice', (t) async {
      await t.tab(3);
      await t.open(find.text('Kitebridge Labs'));
      await t.open(find.text('New invoice'));
      await t.tap(find.textContaining('of unbilled work'));
      await settle(t);
    }),
    Shot('estimates', (t) async {
      await t.tab(1);
      await t.open(find.text('Estimates'));
    }),
    Shot('estimate_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Estimates'));
      await t.open(find.text('Workshop slide templates'));
    }),
    Shot('edit_estimate', (t) async {
      await t.tab(1);
      await t.open(find.text('Estimates'));
      await t.open(find.text('Autumn menu and window art'));
      await t.open(find.byTooltip('Edit estimate'));
    }),
    Shot('recurring', (t) async {
      await t.tab(1);
      await t.open(find.text('Recurring'));
    }),
    Shot('recurring_schedule', (t) async {
      await t.tab(1);
      await t.open(find.text('Recurring'));
      await t.open(find.text('Website care plan'));
    }),
    Shot('time', (t) => t.tab(2)),
    Shot('expenses', (t) async {
      await t.tab(2);
      await t.tap(find.text('Expenses'));
    }),
    Shot('edit_expense', (t) async {
      await t.tab(2);
      await t.open(find.text('Expenses'));
      await t.open(find.text('Type Foundry Nine'));
    }),
    Shot('log_time', (t) async {
      await t.tab(2);
      await t.open(find.text('Email templates'));
    }),
    Shot('billed_time', (t) async {
      await t.tab(2);
      await t.open(find.text('Landing page design'));
    }),
    Shot('clients', (t) => t.tab(3)),
    Shot('client_detail', (t) async {
      await t.tab(3);
      await t.open(find.text('Northlight Studio'));
    }),
    Shot('edit_client', (t) async {
      await t.tab(3);
      await t.open(find.text('Northlight Studio'));
      await t.open(find.byTooltip('Edit client'));
    }),
    Shot('reports', (t) => t.tab(4)),
    Shot('activity', (t) => t.open(find.byTooltip('Activity'))),
    Shot('letterhead', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Letterhead and payment details'));
    }),
    Shot('catalogue', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Catalogue'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
