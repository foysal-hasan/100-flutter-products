import 'package:skybound/app.dart';
import 'package:skybound/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _results(WidgetTester t) => t.open(find.text('Search flights'));

Future<void> _fares(WidgetTester t) async {
  await _results(t);
  await t.open(find.text('Coral Wings'));
  await t.open(find.text('Nordlys'));
}

Future<void> _seats(WidgetTester t) async {
  await _fares(t);
  await t.open(find.text('Continue'));
  await t.open(find.text('Seats'));
}

Future<void> _extras(WidgetTester t) async {
  await _seats(t);
  await t.open(find.text('Next flight'));
  await t.open(find.text('Extras'));
}

void main() => screenTour(
  name: 'skybound',
  seed: mockSeed,
  app: (services) => SkyboundApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_fares',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('book', (t) async {}),
    Shot('airports', (t) => t.open(find.text('London (LHR)'))),
    Shot('fare_calendar', (t) => t.open(find.text('Depart'))),
    Shot('travellers_and_cabin', (t) async {
      await t.open(find.text('Travellers and cabin'));
    }),
    Shot('results', _results),
    Shot('result_filters', (t) async {
      await _results(t);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('fares', (t) async {
      await _fares(t);
      await t.drag(find.byType(CustomScrollView), const Offset(0, -230));
    }),
    Shot('passengers', (t) async {
      await _fares(t);
      await t.open(find.text('Continue'));
    }),
    Shot('seats', _seats),
    Shot('extras', _extras),
    Shot('review', (t) async {
      await _extras(t);
      await t.open(find.text('Review'));
    }),
    Shot('trips', (t) => t.tab(1)),
    Shot('booking', (t) async {
      await t.tab(1);
      await t.open(find.text('SKY7Q2'));
    }),
    Shot('boarding_pass', (t) async {
      await t.tab(1);
      await t.open(find.text('SKY7Q2'));
      await t.open(find.text('Check in'));
    }),
    Shot('change_flight', (t) async {
      await t.tab(1);
      await t.open(find.text('LHX4PM'));
      await t.open(find.text('Change DAC to LHR'));
    }),
    Shot('fare_watch', (t) => t.tab(2)),
    Shot('watch_a_route', (t) async {
      await t.tab(2);
      await t.open(find.text('Watch a route'));
      await t.open(find.text('Choose'));
      await t.enterText(find.byType(TextField), 'SIN');
      await settle(t);
      await t.open(find.text('Singapore').first);
      await t.open(find.text('Choose'));
      await t.open(find.bySemanticsLabel(RegExp(r', \$')).at(12));
    }),
    Shot('flight_status', (t) => t.tab(3)),
    Shot('status_detail', (t) async {
      await t.tab(3);
      await t.open(find.text('Tokyo'));
    }),
    Shot('miles', (t) => t.tab(4)),
    Shot('traveller', (t) async {
      await t.tab(4);
      await t.open(find.text('Noor Hassan'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('book_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
