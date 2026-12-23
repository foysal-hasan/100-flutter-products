import 'package:starchart/app.dart';
import 'package:starchart/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _search(WidgetTester t, String query, String title) async {
  await t.tab(2);
  await t.enterText(find.byType(TextField), query);
  await settle(t);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'starchart',
  seed: mockSeed,
  app: (services) => StarchartApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('tonight', (t) async {}),
    Shot('sky_map', (t) => t.tab(1)),
    Shot('sky_map_selected', (t) async {
      await t.tab(1);
      await t.drag(find.byType(Slider), const Offset(24, 0));
      await settle(t);
      final shortcut = find.byType(InkWell).hitTestable();
      final capella = find.text('Capella');
      await t.tap(capella.evaluate().isEmpty ? shortcut.first : capella.first);
      await settle(t);
    }),
    Shot('explore_planets', (t) => t.tab(2)),
    Shot('explore_deep_sky', (t) async {
      await t.tab(2);
      await t.open(find.text('Deep sky'));
    }),
    Shot('planet', (t) => _search(t, 'saturn', 'Saturn')),
    Shot('planet_you', (t) async {
      await _search(t, 'mars', 'Mars');
      await t.scrollUntilVisible(
        find.text('Did you know'),
        300,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .hitTestable()
            .first,
      );
    }),
    Shot('orbits', (t) async {
      await t.tab(2);
      await t.open(find.text('Orbits'));
    }),
    Shot('compare', (t) async {
      await t.tab(2);
      await t.open(find.text('Compare'));
    }),
    Shot('constellation', (t) => _search(t, 'hunter', 'Orion')),
    Shot('galaxy', (t) => _search(t, 'andromeda gal', 'Andromeda Galaxy')),
    Shot('star', (t) => _search(t, 'sirius', 'Sirius')),
    Shot('moon', (t) => t.open(find.textContaining('lit, rises'))),
    Shot('plan', (t) => t.open(find.text('Your plan'))),
    Shot('events', (t) => t.tab(3)),
    Shot('meteor_shower', (t) async {
      await t.tab(3);
      await t.open(find.text('Meteors'));
      await t.open(find.text('Perseids peak'));
    }),
    Shot('log', (t) => t.tab(4)),
    Shot('log_sighting', (t) async {
      await _search(t, 'm42', 'Orion Nebula');
      await t.open(find.text('Log sighting'));
    }),
    Shot('sites', (t) => t.open(find.text('Lisbon'))),
    Shot('new_site', (t) async {
      await t.open(find.text('Lisbon'));
      await t.open(find.text('Add site'));
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('red_light', (t) => t.open(find.byTooltip('Red light'))),
    Shot('tonight_light', (t) async {}, mode: ThemeMode.light),
  ],
);
