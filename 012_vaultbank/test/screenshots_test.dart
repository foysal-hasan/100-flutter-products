import 'package:vaultbank/app.dart';
import 'package:vaultbank/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _review(WidgetTester t) async {
  await t.open(find.text('Send'));
  await t.enterText(find.byKey(const ValueKey('amount')), '64.00');
  await t.open(find.text('Review payment'));
}

void main() => screenTour(
  name: 'vaultbank',
  seed: mockSeed,
  app: (services) => VaultBankApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_safety',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('account', (t) => t.open(find.text('Everyday'))),
    Shot('statement', (t) async {
      await t.open(find.text('Everyday'));
      await t.open(find.text('Statements'));
    }),
    Shot('vault', (t) => t.open(find.text('Kyoto in spring'))),
    Shot('vault_deposit', (t) async {
      await t.open(find.text('Kyoto in spring'));
      await t.open(find.text('Add money'));
    }),
    Shot('new_vault', (t) => t.open(find.text('New vault'))),
    Shot('cards', (t) => t.tab(1)),
    Shot('card_security', (t) async {
      await t.tab(1);
      await t.open(find.text('Limits, number and security'));
    }),
    Shot('new_card', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('New card'));
    }),
    Shot('pay', (t) => t.tab(2)),
    Shot('payee', (t) async {
      await t.tab(2);
      await t.open(find.text('Mira Solberg'));
    }),
    Shot('new_payee', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('New payee'));
    }),
    Shot('send', (t) => t.open(find.text('Send'))),
    Shot('review', _review),
    Shot('receipt', (t) async {
      await _review(t);
      await t.open(find.text(r'Send $64.00'));
    }),
    Shot('move', (t) => t.open(find.text('Move'))),
    Shot('schedule', (t) => t.open(find.text('Schedule'))),
    Shot('history', (t) => t.tab(3)),
    Shot('history_filters', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('transaction', (t) async {
      await t.tab(3);
      await t.open(find.text('Brightloaf Bakery'));
    }),
    Shot('report_problem', (t) async {
      await t.tab(3);
      await t.open(find.text('Brightloaf Bakery'));
      await t.open(find.text('Report a problem'));
    }),
    Shot('problem_status', (t) async {
      await t.open(find.byTooltip('Inbox'));
      await t.open(find.text('We are reviewing your report'));
    }),
    Shot('insights', (t) => t.tab(4)),
    Shot('insights_category', (t) async {
      await t.tab(4);
      await t.open(find.text('Food'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
