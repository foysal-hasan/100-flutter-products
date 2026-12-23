import 'package:satoshi_view/app.dart';
import 'package:satoshi_view/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'satoshi_view',
  seed: mockSeed,
  app: (services) => SatoshiViewApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_plans',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('portfolio', (t) async {}),
    Shot('portfolio_coins', (t) async {
      await t.drag(find.byType(ListView).first, const Offset(0, -560));
    }),
    Shot('coin', (t) async {
      await t.tab(1);
      await t.open(find.text('Bitcoin'));
    }),
    Shot('position', (t) async {
      await t.tab(1);
      await t.open(find.text('Ethereum'));
      await t.open(find.textContaining('purchase lots'));
    }),
    Shot('alert_form', (t) async {
      await t.tab(1);
      await t.open(find.text('Bitcoin'));
      await t.open(find.byTooltip('Create price alert'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('market', (t) => t.tab(1)),
    Shot('activity', (t) => t.tab(2)),
    Shot('transaction', (t) async {
      await t.tab(2);
      await t.open(find.text('Sold BTC'));
    }),
    Shot('new_transaction', (t) => t.open(find.text('Buy'))),
    Shot('import', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Import CSV'));
      await t.open(find.text('Try an example'));
    }),
    Shot('wallets', (t) => t.open(find.text('Wallets'))),
    Shot('wallet', (t) async {
      await t.open(find.text('Wallets'));
      await t.open(find.text('Phone wallet'));
    }),
    Shot('plan', (t) => t.tab(3)),
    Shot('plan_form', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('New savings plan'));
    }),
    Shot('simulator', (t) async {
      await t.tab(3);
      await t.open(find.text('What if I had saved?'));
    }),
    Shot('rebalance', (t) async {
      await t.tab(3);
      await t.open(find.text('Rebalance'));
    }),
    Shot('targets', (t) async {
      await t.tab(3);
      await t.open(find.text('Rebalance'));
      await t.open(find.byTooltip('Edit targets'));
    }),
    Shot('tax_report', (t) async {
      await t.tab(3);
      await t.open(find.text('Tax report'));
    }),
    Shot('converter', (t) => t.tab(4)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('portfolio_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
