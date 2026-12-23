import 'package:solemate/app.dart';
import 'package:solemate/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _catalog(WidgetTester t) =>
    t.open(find.text('Search model, brand or colour'));

Future<void> _sneaker(WidgetTester t, String name) async {
  await _catalog(t);
  await t.enterText(find.byType(TextField), name);
  await settle(t);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.open(find.text(name).last);
}

Future<void> _winningCart(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Past'));
  await t.open(find.text('Court Legacy "Archive"'));
  await t.open(find.textContaining('Buy your'));
}

Future<void> _order(WidgetTester t, String name) async {
  await t.tab(3);
  await t.open(find.text('Orders'));
  await t.open(find.textContaining(name));
}

void main() => screenTour(
  name: 'solemate',
  seed: mockSeed,
  app: (services) => SolemateApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('shop', (t) async {}),
    Shot('catalog', _catalog),
    Shot('filters', (t) async {
      await _catalog(t);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('sneaker', (t) => _sneaker(t, 'Aero Drift')),
    Shot('size_alert', (t) async {
      await _sneaker(t, 'Tempo Lite');
      await t.open(find.text('43'));
    }),
    Shot('reviews', (t) async {
      await _sneaker(t, 'Aero Drift');
      await t.open(find.text('All 4'));
    }),
    Shot('write_review', (t) async {
      await _sneaker(t, 'Aero Drift');
      await t.open(find.text('All 4'));
      await t.open(find.text('Write a review'));
      await t.open(find.byIcon(Icons.star_outline_rounded).last);
    }),
    Shot('your_fit', (t) => t.open(find.text('Adjust'))),
    Shot('drops', (t) => t.tab(1)),
    Shot('draw', (t) async {
      await t.tab(1);
      await t.open(find.text('Aero Drift "Kiln"').hitTestable());
    }),
    Shot('draw_entries', (t) async {
      await t.tab(1);
      await t.open(find.text('My entries'));
    }),
    Shot('cart', _winningCart),
    Shot('checkout', (t) async {
      await _winningCart(t);
      await t.open(find.text('Checkout'));
    }),
    Shot('order_placed', (t) async {
      await _winningCart(t);
      await t.open(find.text('Checkout'));
      await t.open(find.textContaining('Place order'));
    }),
    Shot('orders', (t) async {
      await t.tab(3);
      await t.open(find.text('Orders'));
    }),
    Shot('order_detail', (t) => _order(t, 'Fjord Trail Low')),
    Shot('return_items', (t) async {
      await _order(t, 'Harbor Suede');
      await t.open(find.text('Return items'));
      await t.open(find.text('Harbor Suede'));
      await t.open(find.text('Too large'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').hitTestable())),
    Shot('you', (t) => t.tab(3)),
    Shot('saved_pairs', (t) async {
      await t.tab(3);
      await t.open(find.text('Saved pairs'));
    }),
    Shot('size_alerts', (t) async {
      await t.tab(3);
      await t.open(find.text('Size alerts'));
    }),
    Shot('address_form', (t) async {
      await t.tab(3);
      await t.open(find.text('Addresses'));
      await t.open(find.text('Studio'));
    }),
    Shot('settings', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('shop_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
