import 'package:gadgetry/app.dart';
import 'package:gadgetry/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _gadget(WidgetTester t, String name) async {
  await t.enterText(find.byType(TextField).hitTestable(), name);
  await settle(t);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.open(find.text(name).last);
}

Future<void> _cart(WidgetTester t) async {
  await _gadget(t, 'AeroBook 14');
  await t.open(find.text('Add to cart'));
  await t.open(find.text('View cart'));
  await t.open(find.text('Shield plan'));
}

Future<void> _account(WidgetTester t, String row) async {
  await t.tab(4);
  await t.open(find.text(row));
}

void main() => screenTour(
  name: 'gadgetry',
  seed: mockSeed,
  app: (services) => GadgetryApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('store', (t) async {}),
    Shot('refine', (t) => t.open(find.byTooltip('Sort and refine'))),
    Shot('gadget', (t) => _gadget(t, 'AeroBook 14')),
    Shot('price_history', (t) async {
      await _gadget(t, 'Hush Over-Ear');
      await t.drag(
        find.byType(Scrollable).hitTestable().first,
        const Offset(0, -330),
      );
      await settle(t);
    }),
    Shot('price_alert', (t) async {
      await _gadget(t, 'Tempo Watch S');
      await t.open(find.text('Tell me when it drops'));
    }),
    Shot('compare', (t) async {
      await t.open(find.text('Laptops').hitTestable());
      await t.open(find.byTooltip('Compare').first);
      await t.tab(1);
      await t.open(find.text('Forge 16 Creator').hitTestable());
    }),
    Shot('devices', (t) => t.tab(2)),
    Shot('device', (t) async {
      await t.tab(2);
      await t.open(find.text('AeroBook 14'));
    }),
    Shot('register_device', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Register a device'));
    }),
    Shot('report_fault', (t) async {
      await t.tab(2);
      await t.open(find.text('AeroBook 14'));
      await t.open(find.text('Report a fault'));
      await t.open(find.text('Liquid damage'));
    }),
    Shot('repair', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('back around'));
    }),
    Shot('trade_in', (t) => _account(t, 'Trade-in')),
    Shot('trade_in_offer', (t) async {
      await _account(t, 'Trade-in');
      await t.open(find.text('Get an offer'));
      await t.open(find.text('Pixelon 7'));
    }),
    Shot('cart', _cart),
    Shot('checkout', (t) async {
      await _cart(t);
      await t.open(find.text('Checkout'));
      await t.open(find.text('Pixelon 8'));
    }),
    Shot('order_placed', (t) async {
      await _cart(t);
      await t.open(find.text('Checkout'));
      await t.open(find.textContaining('Place order'));
    }),
    Shot('orders', (t) => _account(t, 'Orders')),
    Shot('order_detail', (t) async {
      await _account(t, 'Orders');
      await t.open(find.textContaining('back to claim'));
    }),
    Shot('price_alerts', (t) => _account(t, 'Price alerts')),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').hitTestable())),
    Shot('account', (t) => t.tab(4)),
    Shot('addresses', (t) => _account(t, 'Addresses')),
    Shot('address_form', (t) async {
      await _account(t, 'Addresses');
      await t.open(find.text('Work'));
    }),
    Shot('settings', (t) => _account(t, 'Settings')),
    Shot('store_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('devices_dark', (t) => t.tab(2), mode: ThemeMode.dark),
  ],
);
