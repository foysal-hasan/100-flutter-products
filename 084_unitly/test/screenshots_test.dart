import 'package:unitly/app.dart';
import 'package:unitly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _query(WidgetTester t, String text) async {
  await t.enterText(find.byKey(const ValueKey('query')), text);
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(t);
}

void main() => screenTour(
  name: 'unitly',
  seed: mockSeed,
  app: (services) => UnitlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_kitchen',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('convert', (t) async {}),
    Shot('typed_conversion', (t) => _query(t, '5 ft 11 in to cm')),
    Shot('converter', (t) async {
      await _query(t, '42.195 km to mi');
      await t.open(find.text('26.2188 mi'));
    }),
    Shot('table', (t) async {
      await _query(t, 'temperature');
      await t.open(find.text('Temperature'));
      await t.open(find.byTooltip('Conversion table'));
    }),
    Shot('unit', (t) async {
      await _query(t, 'data');
      await t.open(find.text('Data'));
      await t.open(find.text('Gigabyte'));
    }),
    Shot('sizes', (t) async {
      await t.open(find.text('Shoe and clothing sizes'));
      await t.open(find.text('39'));
    }),
    Shot('own_units', (t) => t.open(find.text('My own units'))),
    Shot('new_unit', (t) async {
      await t.open(find.text('My own units'));
      await t.open(find.text('New unit'));
    }),
    Shot('kitchen', (t) => t.tab(1)),
    Shot('recipe', (t) async {
      await t.tab(1);
      await t.open(find.text('Oat cookies'));
      await t.open(find.text('Metric'));
      await t.open(find.text('Eggs'));
    }),
    Shot('edit_recipe', (t) async {
      await t.tab(1);
      await t.open(find.text('Blueberry pancakes'));
      await t.open(find.byTooltip('Edit recipe'));
    }),
    Shot('projects', (t) => t.tab(2)),
    Shot('project', (t) async {
      await t.tab(2);
      await t.open(find.text('Bookshelf'));
    }),
    Shot('measurement', (t) async {
      await t.tab(2);
      await t.open(find.text('Bookshelf'));
      await t.open(find.text('Back rails'));
    }),
    Shot('history', (t) => t.tab(3)),
    Shot('favourites', (t) async {
      await t.tab(3);
      await t.open(find.text('Favourites'));
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('convert_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
