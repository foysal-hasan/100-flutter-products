import 'package:parcelo/app.dart';
import 'package:parcelo/data/mock_seed.dart';
import 'package:parcelo/domain/carrier.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'parcelo',
  seed: mockSeed,
  app: (services) => ParceloApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('parcels', (t) async {}),
    Shot('parcel', (t) => t.open(find.text('Running shoes'))),
    Shot('delivery_options', (t) async {
      await t.open(find.text('Yoga mat'));
      await t.open(find.text('Nobody was home'));
      await t.open(find.text('Send to a pickup point'));
    }),
    Shot('collect', (t) async {
      await t.open(find.text('Espresso grinder'));
      await t.open(find.textContaining('Collect it at'));
    }),
    Shot('track_a_parcel', (t) async {
      await t.open(find.text('Track'));
      await t.enterText(
        find.byType(TextFormField).first,
        Carrier.roadrunner.codeFor(9134),
      );
    }),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('calendar', (t) => t.tab(1)),
    Shot('send', (t) async {
      await t.tab(2);
      await t.open(find.text('Choose a recipient'));
      await t.open(find.text('Devon Achebe'));
    }),
    Shot('shipping_label', (t) async {
      await t.open(find.text('Knitted scarf'));
      await t.open(find.text('Shipping label'));
    }),
    Shot('stats', (t) => t.tab(3)),
    Shot('carrier', (t) async {
      await t.tab(3);
      await t.open(find.text('Swiftline'));
    }),
    Shot('more', (t) => t.tab(4)),
    Shot('address_book', (t) async {
      await t.tab(4);
      await t.open(find.text('Address book'));
    }),
    Shot('edit_address', (t) async {
      await t.tab(4);
      await t.open(find.text('Address book'));
      await t.open(find.text('Marta Lindqvist'));
    }),
    Shot('claims', (t) async {
      await t.tab(4);
      await t.open(find.text('Claims'));
    }),
    Shot('claim', (t) async {
      await t.tab(4);
      await t.open(find.text('Claims'));
      await t.open(find.text('Approved'));
    }),
    Shot('report_a_problem', (t) async {
      await t.open(find.text('Camera strap'));
      await t.open(find.text('Report a problem'));
    }),
    Shot('archive', (t) async {
      await t.tab(4);
      await t.open(find.text('Archive'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.text('Settings'));
    }),
    Shot('parcels_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
