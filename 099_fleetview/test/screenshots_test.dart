import 'package:fleetview/app.dart';
import 'package:fleetview/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _vehicle(WidgetTester t, String name) async {
  await t.tab(2);
  await t.open(find.text(name).hitTestable());
}

void main() => screenTour(
  name: 'fleetview',
  seed: mockSeed,
  app: (services) => FleetViewApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('map', (t) async {}),
    Shot('map_vehicle', (t) => t.open(find.byTooltip('Hauler 01'))),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('trips', (t) => t.tab(1)),
    Shot('trip', (t) async {
      await t.tab(1);
      await t.open(find.textContaining('#2040'));
    }),
    Shot('plan_trip', (t) async {
      await t.tab(1);
      await t.open(find.byIcon(Icons.add_rounded).hitTestable());
      await t.enterText(find.byType(EditableText).first, 'Steel beams');
      await t.enterText(find.byType(EditableText).last, '9600');
    }),
    Shot('fleet', (t) => t.tab(2)),
    Shot('vehicle', (t) => _vehicle(t, 'Flatbed 08')),
    Shot('vehicle_form', (t) async {
      await _vehicle(t, 'Flatbed 08');
      await t.open(find.byTooltip('Edit vehicle'));
    }),
    Shot('safety_check', (t) async {
      await _vehicle(t, 'Reefer 07');
      await t.open(find.text('Check'));
      await t.open(find.byTooltip('Brakes and handbrake is fine'));
      await t.open(find.byTooltip('Tyres and wheel nuts failed'));
      await t.open(find.text('Mark the rest as fine'));
    }),
    Shot('fuel_history', (t) async {
      await _vehicle(t, 'Flatbed 08');
      await t.open(find.text('History'));
    }),
    Shot('record_fuel', (t) async {
      await _vehicle(t, 'Reefer 07');
      await t.open(find.text('Fuel').first);
    }),
    Shot('drivers', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('Drivers'));
    }),
    Shot('driver', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('Drivers'));
      await t.open(find.text('Lars Holt').hitTestable());
    }),
    Shot('driver_form', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('Drivers'));
      await t.open(find.text('Lars Holt').hitTestable());
      await t.open(find.byTooltip('Edit driver'));
    }),
    Shot('workshop', (t) => t.tab(3)),
    Shot('work_order', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('#514'));
    }),
    Shot('new_work_order', (t) async {
      await _vehicle(t, 'Flatbed 08');
      await t.open(find.text('Repair'));
      await t.enterText(find.byType(EditableText).first, 'Worn load straps');
      await t.enterText(
        find.byType(EditableText).last,
        'Two straps on the left side are frayed. Replace before the next load.',
      );
    }),
    Shot('service_plan', (t) async {
      await t.tab(3);
      await t.open(find.text('Service plan'));
    }),
    Shot('reports', (t) => t.tab(4)),
    Shot('audit_trail', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Audit trail'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('map_light', (t) async {}, mode: ThemeMode.light),
    Shot(
      'vehicle_light',
      (t) => _vehicle(t, 'Hauler 02'),
      mode: ThemeMode.light,
    ),
  ],
);
