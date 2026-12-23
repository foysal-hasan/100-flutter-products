import 'package:plantora/app.dart';
import 'package:plantora/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _addToBasket(WidgetTester t, String name) async {
  await t.tab(2);
  await t.open(find.text(name));
  await t.open(find.textContaining('Add to basket'));
  await t.open(find.text('View'));
}

Future<void> _account(WidgetTester t, String row) async {
  await t.open(find.byTooltip('Account').hitTestable());
  await t.open(find.text(row));
}

Future<void> _guaranteedOrder(WidgetTester t) async {
  await _account(t, 'Orders');
  await t.open(find.textContaining('String of Hearts'));
}

void main() => screenTour(
  name: 'plantora',
  seed: mockSeed,
  app: (services) => PlantoraApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('garden', (t) => t.tab(1)),
    Shot('garden_plant', (t) async {
      await t.tab(1);
      await t.open(find.text('Monty'));
    }),
    Shot('journal', (t) async {
      await t.tab(1);
      await t.open(find.text('Monty'));
      await t.scrollUntilVisible(
        find.text('First split leaf!'),
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
    }),
    Shot('journal_note', (t) async {
      await t.tab(1);
      await t.open(find.text('Monty'));
      await t.open(find.text('Add note'));
    }),
    Shot('doctor', (t) async {
      await t.open(find.text('Doctor'));
      await t.open(find.text('Orbit').hitTestable());
      await t.open(find.text('Yellow leaves'));
    }),
    Shot('holiday', (t) => t.open(find.text('Holiday'))),
    Shot('care_log', (t) => t.open(find.text('Care log'))),
    Shot('spaces', (t) => _account(t, 'Spaces')),
    Shot('shop', (t) => t.tab(2)),
    Shot('filters', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('plant', (t) async {
      await t.tab(2);
      await t.open(find.text('Peace Lily'));
    }),
    Shot('supplies', (t) async {
      await t.tab(2);
      await t.open(find.text('Supplies'));
    }),
    Shot('supply', (t) async {
      await t.tab(2);
      await t.open(find.text('Supplies'));
      await t.open(find.text('Airy Potting Mix'));
    }),
    Shot('basket', (t) => _addToBasket(t, 'Snake Plant')),
    Shot('delivery_day', (t) async {
      await _addToBasket(t, 'Snake Plant');
      await t.open(find.text('Choose delivery day'));
    }),
    Shot('order_placed', (t) async {
      await _addToBasket(t, 'Snake Plant');
      await t.open(find.text('Choose delivery day'));
      await t.open(find.textContaining('Order for'));
    }),
    Shot('orders', (t) => _account(t, 'Orders')),
    Shot('order_detail', _guaranteedOrder),
    Shot('guarantee_claim', (t) async {
      await _guaranteedOrder(t);
      await t.open(find.text('Report a problem'));
      await t.open(find.text('Broken in transit'));
    }),
    Shot('add_to_garden', (t) async {
      await _guaranteedOrder(t);
      await t.open(find.text('Add to garden'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').hitTestable())),
    Shot('account', (t) => t.open(find.byTooltip('Account').hitTestable())),
    Shot('wish_list', (t) => _account(t, 'Wish list')),
    Shot('addresses', (t) => _account(t, 'Addresses')),
    Shot('address_form', (t) async {
      await _account(t, 'Addresses');
      await t.open(find.text('Mum'));
    }),
    Shot('settings', (t) => _account(t, 'Settings')),
    Shot('garden_dark', (t) => t.tab(1), mode: ThemeMode.dark),
  ],
);
