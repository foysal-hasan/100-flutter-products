import 'package:railmate/app.dart';
import 'package:railmate/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _results(WidgetTester t) async {
  await t.open(find.byTooltip('Swap stations'));
  await t.open(find.text('Northgate').first);
  await t.open(find.text('Fenmoor'));
  await t.open(find.text('Find trains'));
}

Future<void> _journey(WidgetTester t) async {
  await _results(t);
  await t.open(find.textContaining('platform'));
}

Future<void> _wallet(WidgetTester t, String segment) async {
  await t.tab(3);
  await t.open(find.text(segment));
}

void main() => screenTour(
  name: 'railmate',
  seed: mockSeed,
  app: (services) => RailmateApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_delays',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('plan', (t) async {}),
    Shot('stations', (t) => t.open(find.text('Harbour Cross'))),
    Shot('results', _results),
    Shot('journey', _journey),
    Shot('checkout', (t) async {
      await _journey(t);
      await t.open(find.text('Choose seats'));
    }),
    Shot('seats', (t) async {
      await _journey(t);
      await t.open(find.text('Choose seats'));
      await t.open(find.text('Change'));
    }),
    Shot('departures', (t) => t.tab(1)),
    Shot('train', (t) async {
      await t.tab(1);
      await t.open(find.text('Southport Bay'));
    }),
    Shot('station', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Station details'));
    }),
    Shot('network_map', (t) => t.tab(2)),
    Shot('wallet', (t) => t.tab(3)),
    Shot('ticket', (t) async {
      await t.tab(3);
      await t.open(find.text('Northgate to Harbour Cross'));
    }),
    Shot('history', (t) => _wallet(t, 'History')),
    Shot('delay_claim', (t) async {
      await _wallet(t, 'History');
      await t.open(find.text('Claim'));
      await t.open(find.textContaining('minutes late'));
    }),
    Shot('passes', (t) => _wallet(t, 'Passes')),
    Shot('renew_pass', (t) async {
      await _wallet(t, 'Passes');
      await t.open(find.text('Renew'));
    }),
    Shot('edit_route', (t) async {
      await t.open(find.byTooltip('Edit To work'));
    }),
    Shot('insights', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Travel insights'));
    }),
    Shot('notifications', (t) => t.open(find.byTooltip('Notifications'))),
    Shot('settings', (t) => t.open(find.byTooltip('Account and settings'))),
    Shot('plan_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
