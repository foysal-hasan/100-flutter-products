import 'package:subtrack/app.dart';
import 'package:subtrack/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'subtrack',
  seed: mockSeed,
  app: (services) => SubTrackApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_alerts', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('overview', (t) async {}),
    Shot('calendar', (t) => t.tab(1)),
    Shot('subscriptions', (t) => t.tab(2)),
    Shot('insights', (t) => t.tab(3)),
    Shot('subscription_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Streamly'));
    }),
    Shot('pause', (t) async {
      await t.tab(2);
      await t.open(find.text('Tunebox'));
      await t.open(find.text('Pause'));
    }),
    Shot('price_change', (t) async {
      await t.tab(2);
      await t.open(find.text('Tunebox'));
      await t.open(find.text('The price changed'));
      await t.enterText(find.byKey(const ValueKey('new_price')), '12.99');
    }),
    Shot('cancel', (t) async {
      await t.tab(2);
      await t.open(find.text('Greenbox Recipes'));
      await t.open(find.text('Cancel it'));
    }),
    Shot('choose_service', (t) async {
      await t.tab(2);
      await t.open(find.text('Add'));
    }),
    Shot('new_subscription', (t) async {
      await t.tab(2);
      await t.open(find.text('Add'));
      await t.open(find.text('Mindframe AI'));
    }),
    Shot('check_up', (t) => t.open(find.textContaining('hardly use'))),
    Shot('sharing', (t) => t.open(find.text('to collect from others'))),
    Shot('person', (t) async {
      await t.open(find.text('to collect from others'));
      await t.open(find.text('Nadia Holm'));
    }),
    Shot('cards', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Cards'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('overview_light', (t) async {}, mode: ThemeMode.light),
  ],
);
