import 'package:fuelmate/app.dart';
import 'package:fuelmate/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'fuelmate',
  seed: mockSeed,
  app: (services) => FuelMateApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('dashboard', (t) async {}),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('log_menu', (t) => t.open(find.byType(FloatingActionButton).first)),
    Shot('new_fill_up', (t) async {
      await t.open(find.byType(FloatingActionButton).first);
      await t.open(find.text('Fill-up'));
      final fields = find.byType(TextFormField);
      await t.enterText(fields.at(0), '50840');
      await t.enterText(fields.at(1), '38.5');
      await t.enterText(fields.at(2), '1.719');
    }),
    Shot('new_expense', (t) async {
      await t.open(find.byType(FloatingActionButton).first);
      await t.open(find.text('Expense'));
    }),
    Shot('log', (t) => t.tab(1)),
    Shot('fill_up', (t) async {
      await t.tab(1);
      await t.open(find.textContaining('Redline Fuel'));
    }),
    Shot('service_visit', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).first, 'brake pads');
      await settle(t);
      await t.open(find.widgetWithText(ListTile, 'Brake pads'));
    }),
    Shot('service', (t) => t.tab(2)),
    Shot('mark_done', (t) async {
      await t.tab(2);
      await t.open(find.text('Mark done'));
    }),
    Shot('new_reminder', (t) async {
      await t.tab(2);
      await t.open(find.text('Reminder'));
    }),
    Shot('stats', (t) => t.tab(3)),
    Shot('garage', (t) => t.tab(4)),
    Shot('vehicle', (t) async {
      await t.tab(4);
      await t.open(find.text('Orion Hatch').last);
    }),
    Shot('edit_vehicle', (t) async {
      await t.tab(4);
      await t.open(find.text('Trailer Max'));
      await t.open(find.byTooltip('Edit vehicle'));
    }),
    Shot('edit_document', (t) async {
      await t.tab(4);
      await t.open(find.text('Orion Hatch').last);
      await t.open(find.textContaining('City test centre'));
    }),
    Shot('trips', (t) => t.open(find.text('Trips'))),
    Shot('edit_trip', (t) async {
      await t.open(find.text('Trips'));
      await t.open(find.textContaining('Lakeside print works'));
    }),
    Shot('station_prices', (t) => t.open(find.text('Stations'))),
    Shot('station', (t) async {
      await t.open(find.text('Stations'));
      await t.open(find.text('Redline Fuel, Ring Road'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('dashboard_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
