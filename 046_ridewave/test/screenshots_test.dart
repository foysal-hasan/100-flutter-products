import 'package:ridewave/app.dart';
import 'package:ridewave/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _account(WidgetTester t, String label) async {
  await t.tab(3);
  await t.open(find.text(label));
}

Future<void> _ride(WidgetTester t, int seconds) async {
  await t.open(find.text('Home'));
  await t.open(find.textContaining('Request Wave'));
  await t.pump(Duration(seconds: seconds));
  await settle(t);
}

void main() => screenTour(
  name: 'ridewave',
  seed: mockSeed,
  app: (services) => RideWaveApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_reserve',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('search', (t) => t.open(find.text('Search a place or address'))),
    Shot('choose_ride', (t) => t.open(find.text('Home'))),
    Shot('edit_route', (t) async {
      await t.open(find.text('Home'));
      await t.open(find.text('Edit route'));
      await t.open(find.textContaining('Add a stop'));
      await t.open(find.text('Market Hall'));
    }),
    Shot('driver_arriving', (t) => _ride(t, 4)),
    Shot('on_trip_share', (t) async {
      await _ride(t, 14);
      await t.open(find.text('Share trip'));
    }),
    Shot('rate_trip', (t) => _ride(t, 24)),
    Shot('trips', (t) => t.tab(1)),
    Shot('receipt', (t) async {
      await t.tab(1);
      await t.open(find.text('Meridian Airport'));
    }),
    Shot('upcoming', (t) async {
      await t.tab(1);
      await t.open(find.text('Upcoming'));
    }),
    Shot('reservation', (t) async {
      await t.tab(1);
      await t.open(find.text('Upcoming'));
      await t.open(find.text('Meridian Airport'));
    }),
    Shot('reserve_form', (t) async {
      await t.open(find.byTooltip('Reserve for later'));
      await t.open(find.text('Where to?'));
      await t.open(find.text('Botanic Garden'));
    }),
    Shot('driver_profile', (t) async {
      await _account(t, 'Drivers');
      await t.open(find.text('Ibrahim Noor'));
    }),
    Shot('wallet', (t) => t.tab(2)),
    Shot('add_card', (t) async {
      await t.tab(2);
      await t.open(find.text('Add card'));
      await t.enterText(find.byType(TextField).first, '4242424242424242');
    }),
    Shot('promos', (t) async {
      await t.tab(2);
      await t.open(find.text('Promos'));
    }),
    Shot('account', (t) => t.tab(3)),
    Shot('insights', (t) => _account(t, 'Insights')),
    Shot('expenses', (t) => _account(t, 'Business expenses')),
    Shot('saved_places', (t) => _account(t, 'Saved places')),
    Shot('edit_place', (t) async {
      await _account(t, 'Saved places');
      await t.open(find.byTooltip('Manage Home'));
      await t.open(find.text('Edit'));
    }),
    Shot('drop_a_pin', (t) async {
      await _account(t, 'Saved places');
      await t.open(find.text('Add place'));
      await t.open(find.text('Choose an address'));
      await t.open(find.text('Choose on the map'));
      await t.tapAt(const Offset(250, 250));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('support_chat', (t) async {
      await _account(t, 'Support requests');
      await t.open(find.text('I left something behind'));
    }),
    Shot('new_request', (t) async {
      await _account(t, 'Support requests');
      await t.open(find.text('New request'));
    }),
    Shot('trusted_contacts', (t) => _account(t, 'Trusted contacts')),
    Shot('settings', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
