import 'package:fleetview/core/core.dart';

import '../domain/audit.dart';
import '../domain/driver.dart';
import '../domain/workshop.dart';
import 'mappers.dart';
import 'seed_time.dart';
import 'seed_vehicles.dart';
import 'seed_trips.dart';
import 'seed_workshop.dart';

const _drivers = [
  ('Bram Keller', {'B', 'C'}, 420, false),
  ('Nadia Flores', {'B', 'C'}, 260, false),
  ('Isaac Webb', {'B'}, 510, false),
  ('Tess Moreau', {'B'}, 24, false),
  ('Omar Siddiq', {'B', 'C'}, 700, false),
  ('Juno Park', {'B', 'C'}, 330, false),
  ('Lars Holt', {'B', 'C'}, 190, false),
  ('Cleo Adair', {'B', 'D'}, 610, false),
  ('Ravi Menon', {'B', 'C', 'D'}, 480, false),
  ('Greta Nilsen', {'B', 'C'}, 380, true),
];

MockSeed get mockSeed => {
  'vehicles': seedVehicles().map(vehicleToJson).toList(),
  'drivers': [
    for (final (i, (name, licences, days, leave)) in _drivers.indexed)
      driverToJson(
        Driver(
          id: 'd$i',
          name: name,
          phone: '+1 555 01${20 + i}',
          licences: licences,
          licenceUntil: ahead(days: days),
          onLeave: leave,
        ),
      ),
  ],
  'trips': seedTrips().map(tripToJson).toList(),
  'orders': seedOrders().map(orderToJson).toList(),
  'fuel': seedFuel().map(fuelToJson).toList(),
  'inspections': [
    for (final (i, v) in const ['v1', 'v2', 'v6', 'v8', 'v5'].indexed)
      inspectionToJson(
        Inspection(
          id: 'i$i',
          vehicleId: v,
          at: ago(days: i, hours: 2 + i),
          by: const ['Bram Keller', 'Nadia Flores', 'Omar Siddiq'][i % 3],
          failed: i == 1 ? const {CheckItem.mirrors} : const {},
          note: i == 1 ? 'Stone chip in the driver mirror.' : '',
        ),
      ),
  ],
  'safety': [
    for (final (i, (driver, vehicle, kind, days, coached)) in const [
      ('d6', 'v8', 0, 1, false),
      ('d6', 'v8', 1, 2, false),
      ('d6', 'v8', 3, 5, false),
      ('d6', 'v8', 0, 9, true),
      ('d1', 'v2', 1, 3, false),
      ('d1', 'v2', 2, 11, true),
      ('d3', 'v5', 0, 6, false),
      ('d2', 'v3', 2, 8, false),
      ('d2', 'v3', 1, 14, false),
      ('d5', 'v7', 1, 20, true),
      ('d7', 'v10', 1, 26, false),
    ].indexed)
      safetyToJson(
        SafetyEvent(
          id: 's$i',
          driverId: driver,
          vehicleId: vehicle,
          kind: SafetyKind.values[kind],
          at: ago(days: days, hours: i),
          coached: coached,
        ),
      ),
  ],
  'audit': [
    for (final (i, (actor, text, vehicle, hours)) in const [
      ('Bram Keller', 'started trip 2041', 'v1', 1),
      ('Nadia Flores', 'started trip 2040', 'v2', 2),
      ('Hugo Brandt', 'opened order 514', 'v2', 7),
      ('Hugo Brandt', 'scheduled order 513', 'v7', 22),
      ('Alex Morgan', 'assigned Lars Holt to Flatbed 08', 'v8', 49),
      ('Hugo Brandt', 'moved Courier 04 to the workshop', 'v4', 72),
      ('Alex Morgan', 'renewed the permit of Shuttle 09', 'v9', 120),
      ('Alex Morgan', 'added Shuttle 09', 'v9', 480),
    ].indexed)
      auditToJson(
        AuditEntry(
          id: 'a$i',
          at: ago(hours: hours, minutes: i * 7),
          actor: actor,
          text: text,
          vehicleId: vehicle,
        ),
      ),
  ],
};
