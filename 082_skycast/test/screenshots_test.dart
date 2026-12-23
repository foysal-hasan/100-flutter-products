import 'package:skycast/app.dart';
import 'package:skycast/data/mock_seed.dart';

import 'package:skycast/presentation/widgets/air_gauge.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'skycast',
  seed: mockSeed,
  app: (services) => SkycastApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_planner',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('today', (t) async {}),
    Shot('today_details', (t) async {
      await t.scrollUntilVisible(
        find.text('Air quality'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }),
    Shot('ten_days', (t) => t.tab(1)),
    Shot('day', (t) async {
      await t.tab(1);
      await t.open(find.text('Today').first);
    }),
    Shot('air_quality', (t) async {
      final gauge = find.byType(AirGauge);
      await t.open(gauge);
    }),
    Shot('warnings', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('warning', (t) async {
      await t.open(find.byTooltip('Alerts'));
      await t.open(find.textContaining('Thunderstorms'));
    }),
    Shot('watches', (t) async {
      await t.open(find.byTooltip('Alerts'));
      await t.open(find.text('My watches'));
    }),
    Shot('edit_watch', (t) async {
      await t.open(find.byTooltip('Alerts'));
      await t.open(find.text('My watches'));
      await t.open(find.text('Temperature above 28°'));
    }),
    Shot('plan', (t) => t.tab(2)),
    Shot('activity', (t) async {
      await t.tab(2);
      await t.open(find.text('Bike ride'));
    }),
    Shot('new_activity', (t) async {
      await t.tab(2);
      await t.open(find.text('New'));
    }),
    Shot('trip', (t) async {
      await t.tab(2);
      await t.open(find.text('Long weekend in Oslo'));
    }),
    Shot('new_trip', (t) async {
      await t.tab(2);
      await t.open(find.text('New').last);
    }),
    Shot('places', (t) => t.tab(3)),
    Shot('add_place', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Add place'));
    }),
    Shot('compare', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Compare places'));
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('ten_days_dark', (t) => t.tab(1), mode: ThemeMode.dark),
  ],
);
