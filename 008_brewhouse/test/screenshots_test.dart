import 'package:brewhouse/app.dart';
import 'package:brewhouse/data/mock_seed.dart';
import 'package:brewhouse/domain/clock.dart';

import 'support/test_app.dart';

Future<void> _fillBag(WidgetTester t) async {
  await t.open(find.text('Monday armour'));
  await t.tab(1);
  await t.open(find.text('Espresso Tonic'));
  await t.open(find.textContaining(r'Add $'));
  await t.tab(2);
}

void main() {
  Clock.now = () => DateTime(2026, 12, 16, 8, 40);
  screenTour(
    name: 'brewhouse',
    seed: mockSeed,
    app: (services) => BrewhouseApp(services: services),
    shots: [
      Shot('onboarding', (t) async {}, signedIn: false),
      Shot(
        'onboarding_stamps',
        (t) => t.open(find.text('Continue')),
        signedIn: false,
      ),
      Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
      Shot('sign_up', (t) async {
        await t.open(find.text('Skip'));
        await t.open(find.textContaining('Create an account'));
      }, signedIn: false),
      Shot('home', (t) async {}),
      Shot('menu', (t) => t.tab(1)),
      Shot('drink', (t) async {
        await t.tab(1);
        await t.open(find.text('Cardamom Latte'));
      }),
      Shot('drink_options', (t) async {
        await t.tab(1);
        await t.open(find.text('Iced Maple Latte'));
        await t.open(find.text('Large'));
        await t.scrollUntilVisible(
          find.text('Decaf'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
      }),
      Shot('save_usual', (t) async {
        await t.tab(1);
        await t.open(find.text('Cardamom Latte'));
        await t.open(find.byTooltip('Save as usual'));
      }),
      Shot('usuals', (t) => t.open(find.text('Manage'))),
      Shot('bag', _fillBag),
      Shot('checkout', (t) async {
        await _fillBag(t);
        await t.open(find.textContaining('Choose pickup'));
        await t.open(find.text('Use my free drink'));
      }),
      Shot('order_ticket', (t) => t.open(find.text('Brewing now'))),
      Shot('orders', (t) => t.tab(4)),
      Shot('wallet', (t) => t.tab(3)),
      Shot('top_up', (t) async {
        await t.tab(3);
        await t.open(find.text('Top up'));
        await t.open(find.text(r'$50'));
      }),
      Shot('gifts', (t) async {
        await t.tab(3);
        await t.open(find.text('Gifts'));
      }),
      Shot('send_gift', (t) async {
        await t.tab(3);
        await t.open(find.text('Gifts'));
        await t.open(find.text('Send a coffee'));
      }),
      Shot('coffee_pass', (t) async {
        await t.tab(3);
        await t.open(find.text('Filter Club'));
      }),
      Shot('stamps', (t) async {
        await t.tab(3);
        await t.open(find.text('Stamps'));
      }),
      Shot('stores', (t) => t.open(find.text('Canal Yard'))),
      Shot('store', (t) async {
        await t.open(find.text('Canal Yard'));
        await t.open(find.text('Mill Street'));
      }),
      Shot('caffeine', (t) => t.open(find.textContaining('mg today'))),
      Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
      Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
      Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
    ],
  );
}
