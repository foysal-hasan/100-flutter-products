import 'package:forkful/app.dart';
import 'package:forkful/data/mock_seed.dart';
import 'package:forkful/domain/clock.dart';
import 'package:forkful/presentation/widgets/restaurant_card.dart';

import 'support/test_app.dart';

Future<void> _fillCart(WidgetTester t) async {
  await t.open(find.widgetWithText(RestaurantCard, 'Olive Grove'));
  await t.open(find.byTooltip('Add Chicken Souvlaki'));
  await t.open(find.textContaining('Add  \$'));
  await t.open(find.byTooltip('Add Mezze Box'));
  await t.open(find.text('Brown rice'));
  await t.open(find.textContaining('Add  \$'));
}

void main() {
  Clock.now = () => DateTime(2026, 12, 16, 18, 40);
  screenTour(
    name: 'forkful',
    seed: mockSeed,
    app: (services) => ForkfulApp(services: services),
    shots: [
      Shot('onboarding', (t) async {}, signedIn: false),
      Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
      Shot('sign_up', (t) async {
        await t.open(find.text('Skip'));
        await t.open(find.textContaining('Create an account'));
      }, signedIn: false),
      Shot('discover', (t) async {}),
      Shot('filters', (t) => t.open(find.text('Filters'))),
      Shot('search_results', (t) async {
        await t.open(find.text('Restaurants, dishes, cuisines'));
        await t.enterText(find.byType(TextField), 'noodles');
      }),
      Shot(
        'restaurant',
        (t) => t.open(find.widgetWithText(RestaurantCard, 'Koi Kitchen')),
      ),
      Shot('dish_options', (t) async {
        await t.open(find.widgetWithText(RestaurantCard, 'Koi Kitchen'));
        await t.open(find.byTooltip('Add Tonkotsu Ramen'));
        await t.open(find.text('Medium'));
      }),
      Shot('restaurant_reviews', (t) async {
        await t.open(find.widgetWithText(RestaurantCard, 'Koi Kitchen'));
        await t.open(find.text('Info and reviews'));
      }),
      Shot('saved', (t) => t.tab(1)),
      Shot('cart', (t) async {
        await _fillCart(t);
        await t.open(find.text('View cart'));
      }),
      Shot('offers', (t) async {
        await _fillCart(t);
        await t.open(find.text('View cart'));
        await t.open(find.text('Add an offer'));
      }),
      Shot('checkout', (t) async {
        await _fillCart(t);
        await t.open(find.text('View cart'));
        await t.open(find.text('Go to checkout'));
      }),
      Shot('schedule', (t) async {
        await _fillCart(t);
        await t.open(find.text('View cart'));
        await t.open(find.text('Go to checkout'));
        await t.open(find.text('As soon as possible'));
      }),
      Shot('order_tracking', (t) => t.open(find.text('On the way'))),
      Shot('orders', (t) => t.tab(3)),
      Shot('order_receipt', (t) async {
        await t.tab(3);
        await t.open(find.text('Koi Kitchen'));
      }),
      Shot('report_issue', (t) async {
        await t.tab(3);
        await t.open(find.text('Koi Kitchen'));
        await t.open(find.text('Something wrong?'));
        await t.open(find.text('Arrived cold'));
        await t.open(find.textContaining('Pork Gyoza'));
      }),
      Shot('write_review', (t) async {
        await t.tab(3);
        await t.open(find.text('Koi Kitchen'));
        await t.open(find.text('Rate this order'));
        await t.open(find.byIcon(Icons.star_outline_rounded).last);
      }),
      Shot('insights', (t) async {
        await t.tab(3);
        await t.open(find.byTooltip('Spending insights'));
      }),
      Shot('account', (t) => t.tab(4)),
      Shot('rewards', (t) async {
        await t.tab(4);
        await t.open(find.text('Points'));
      }),
      Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
      Shot('addresses', (t) async {
        await t.tab(4);
        await t.open(find.text('Addresses'));
      }),
      Shot('address_form', (t) async {
        await t.tab(4);
        await t.open(find.text('Addresses'));
        await t.open(find.text('New address'));
      }),
      Shot('payment_methods', (t) async {
        await t.tab(4);
        await t.open(find.text('Payment methods'));
      }),
      Shot('card_form', (t) async {
        await t.tab(4);
        await t.open(find.text('Payment methods'));
        await t.open(find.text('New card'));
      }),
      Shot('my_reviews', (t) async {
        await t.tab(4);
        await t.open(find.text('My reviews'));
      }),
      Shot('settings', (t) async {
        await t.tab(4);
        await t.open(find.byTooltip('Settings'));
      }),
      Shot('discover_dark', (t) async {}, mode: ThemeMode.dark),
    ],
  );
}
