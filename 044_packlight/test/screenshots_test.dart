import 'package:packlight/app.dart';
import 'package:packlight/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _trip(WidgetTester t) => t.open(find.text('Island week'));

void main() => screenTour(
  name: 'packlight',
  seed: mockSeed,
  app: (services) => PacklightApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_lists',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('trips', (t) async {}),
    Shot('new_trip', (t) async {
      await t.open(find.text('New trip'));
      await t.enterText(find.byKey(const ValueKey('tripName')), 'Fjord week');
      await t.open(find.text('Hiking'));
    }),
    Shot('trip', _trip),
    Shot('trip_list', (t) async {
      await _trip(t);
      await t.drag(find.byType(ListView).last, const Offset(0, -420));
    }),
    Shot('bags', (t) async {
      await _trip(t);
      await t.open(find.textContaining('nights'));
    }),
    Shot('bag_too_heavy', (t) async {
      await _trip(t);
      await t.open(find.textContaining('nights'));
      await t.open(find.text('Green roller'));
    }),
    Shot('airline_limits', (t) async {
      await _trip(t);
      await t.open(find.textContaining('nights'));
      await t.open(find.text('Green roller'));
      await t.open(find.text('Use an airline limit'));
    }),
    Shot('airport_check', (t) async {
      await _trip(t);
      await t.open(find.text('Airport check'));
    }),
    Shot('before_you_go', (t) async {
      await _trip(t);
      await t.open(find.text('Before you go'));
    }),
    Shot('packing_mode', (t) async {
      await _trip(t);
      await t.open(find.text('Start packing'));
    }),
    Shot('add_item', (t) async {
      await _trip(t);
      await t.open(find.text('Add item'));
      await t.open(find.text('Camera'));
    }),
    Shot('trip_review', (t) async {
      await t.open(find.text('Trade fair'));
      await t.open(find.text('Edit review'));
    }),
    Shot('closet', (t) => t.tab(1)),
    Shot('gear', (t) async {
      await t.tab(1);
      await t.open(find.text('Fleece'));
    }),
    Shot('templates', (t) => t.tab(2)),
    Shot('template', (t) async {
      await t.tab(2);
      await t.open(find.text('One-bag weekend'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('reminders', (t) => t.open(find.byTooltip('Reminders'))),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('trips_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
