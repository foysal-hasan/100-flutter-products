import 'package:campnest/app.dart';
import 'package:campnest/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _site(WidgetTester t, String name) async {
  await t.enterText(find.byType(TextField), name);
  await settle(t);
  await t.open(find.text(name).last);
}

Future<void> _plot(WidgetTester t) async {
  await _site(t, 'Otter Bend');
  await t.open(find.text('Choose a plot'));
  for (final n in [2, 4, 6, 7, 8, 13, 14]) {
    await t.open(find.byKey(ValueKey('plot_$n')));
    if (find.textContaining('Continue').evaluate().isNotEmpty) return;
  }
}

Future<void> _next(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Otter Bend'));
}

void main() => screenTour(
  name: 'campnest',
  seed: mockSeed,
  app: (services) => CampNestApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_plots',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('explore', (t) async {}),
    Shot('region_map', (t) => t.open(find.byTooltip('Show map'))),
    Shot('filters', (t) => t.open(find.text('Filters'))),
    Shot('dates', (t) => t.open(find.text('Any dates'))),
    Shot('campsite', (t) => _site(t, 'Dune Hollow')),
    Shot('choose_dates', (t) async {
      await _site(t, 'Otter Bend');
      await t.open(find.text('Choose a plot'));
    }),
    Shot('choose_plot', _plot),
    Shot('checkout', (t) async {
      await _plot(t);
      await t.open(find.textContaining('Continue'));
      await t.open(find.textContaining('Firewood bundle'));
    }),
    Shot('trips', (t) => t.tab(1)),
    Shot('booking', _next),
    Shot('cancel', (t) async {
      await t.tab(1);
      await t.open(find.text('Mirror Lake Camp'));
      await t.open(find.text('Cancel booking'));
    }),
    Shot('past_trips', (t) async {
      await t.tab(1);
      await t.open(find.text('Past'));
    }),
    Shot('packing', (t) => t.tab(2)),
    Shot('packing_list', (t) async {
      await _next(t);
      await t.open(find.text('Packed'));
    }),
    Shot('camp_kitchen', (t) async {
      await _next(t);
      await t.open(find.text('Camp kitchen'));
    }),
    Shot('shopping_list', (t) async {
      await _next(t);
      await t.open(find.text('Camp kitchen'));
      await t.open(find.textContaining('Shopping'));
    }),
    Shot('essentials', (t) async {
      await t.tab(2);
      await t.open(find.text('Edit'));
    }),
    Shot('saved', (t) => t.tab(3)),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('explore_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
