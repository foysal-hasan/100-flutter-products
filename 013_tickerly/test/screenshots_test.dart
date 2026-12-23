import 'package:tickerly/app.dart';
import 'package:tickerly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _ticket(WidgetTester t) async {
  await t.open(find.text('Orca Logistics'));
  await t.open(find.text('Buy'));
}

void main() => screenTour(
  name: 'tickerly',
  seed: mockSeed,
  app: (services) => TickerlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_orders',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('markets', (t) async {}),
    Shot('activity', (t) => t.open(find.byTooltip('Activity'))),
    Shot('watchlist_editor', (t) => t.open(find.text('Edit Watching'))),
    Shot('discover', (t) => t.tab(1)),
    Shot('screener', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Screener'));
    }),
    Shot('stock', (t) => t.open(find.text('Orca Logistics'))),
    Shot('stock_candles', (t) async {
      await t.open(find.text('Orca Logistics'));
      await t.open(find.byTooltip('Candle chart'));
      await t.open(find.text('1M'));
      await t.drag(find.byType(ListView).last, const Offset(0, 900));
    }),
    Shot('compare', (t) async {
      await t.open(find.text('Novela Systems'));
      await t.open(find.byTooltip('Compare'));
    }),
    Shot('price_alert', (t) async {
      await t.open(find.text('Orca Logistics'));
      await t.open(find.byTooltip('Set a price alert'));
    }),
    Shot('order_ticket', (t) async {
      await _ticket(t);
      await t.tap(find.text('Limit'));
      await t.pump();
      await t.enterText(find.byKey(const ValueKey('shares')), '20');
    }),
    Shot('order_review', (t) async {
      await _ticket(t);
      await t.enterText(find.byKey(const ValueKey('shares')), '100');
      await t.pump();
      await t.open(find.text('Buy 100 shares'));
    }),
    Shot('order_filled', (t) async {
      await _ticket(t);
      await t.enterText(find.byKey(const ValueKey('shares')), '10');
      await t.pump();
      await t.open(find.text('Buy 10 shares'));
      await t.open(find.text('Send order'));
    }),
    Shot('portfolio', (t) => t.tab(2)),
    Shot('performance', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Performance'));
    }),
    Shot('orders', (t) => t.tab(3)),
    Shot('order_history', (t) async {
      await t.tab(3);
      await t.open(find.text('History'));
    }),
    Shot('news', (t) => t.tab(4)),
    Shot('story', (t) async {
      await t.tab(4);
      await t.open(find.textContaining('Orca adds two ports'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('markets_light', (t) async {}, mode: ThemeMode.light),
    Shot(
      'stock_light',
      (t) => t.open(find.text('Orca Logistics')),
      mode: ThemeMode.light,
    ),
  ],
);
