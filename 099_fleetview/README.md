# FleetView

Dispatch, maintenance and running costs of a mixed fleet, from the live map to the last fuel receipt.

## Features

**Map and trips**
- District map where vehicles move along their planned route, with progress and arrival times
- Trip planner that checks load, licence class, papers, driving hours, leave, workshop and overlaps as you type
- Start, late warning, signed delivery; the odometer, tank and position move on with the vehicle

**Vehicles and drivers**
- Search, filter and sort; service interval by distance or time, document expiry, cost per km
- Driver assignment limited to the right licence; hours today, safety score, coaching

**Workshop**
- Walk-round check that opens a work order for faults and grounds the vehicle on critical ones
- Orders with parts and labour, scheduling and manager approval above a limit
- Service plan sorted by urgency; finishing a service restarts the interval

**Fuel and reports**
- Fills with odometer checks, consumption between full tanks, unusual fills marked
- Monthly fuel and workshop costs, cost by vehicle, on-time rate, CSV copy
- Alerts for late trips, services, papers, low fuel, approvals and safety; searchable audit trail

**Roles**: dispatcher, mechanic and fleet manager see different actions. Switch in Settings.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_map.png" alt="Map" width="200"><br><sub>Map</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_map_vehicle.png" alt="Map vehicle" width="200"><br><sub>Map vehicle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_trip.png" alt="Trip" width="200"><br><sub>Trip</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_plan_trip.png" alt="Plan trip" width="200"><br><sub>Plan trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_fleet.png" alt="Fleet" width="200"><br><sub>Fleet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_vehicle.png" alt="Vehicle" width="200"><br><sub>Vehicle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_vehicle_form.png" alt="Vehicle form" width="200"><br><sub>Vehicle form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_safety_check.png" alt="Safety check" width="200"><br><sub>Safety check</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_fuel_history.png" alt="Fuel history" width="200"><br><sub>Fuel history</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_record_fuel.png" alt="Record fuel" width="200"><br><sub>Record fuel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_drivers.png" alt="Drivers" width="200"><br><sub>Drivers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_driver.png" alt="Driver" width="200"><br><sub>Driver</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_driver_form.png" alt="Driver form" width="200"><br><sub>Driver form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_workshop.png" alt="Workshop" width="200"><br><sub>Workshop</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_work_order.png" alt="Work order" width="200"><br><sub>Work order</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_new_work_order.png" alt="New work order" width="200"><br><sub>New work order</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_service_plan.png" alt="Service plan" width="200"><br><sub>Service plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_map_light.png" alt="Map light" width="200"><br><sub>Map light</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_vehicle_light.png" alt="Vehicle light" width="200"><br><sub>Vehicle light</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         map geometry, vehicles, drivers, trips, workshop, fuel, costs, audit and alerts
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets; fleet_scope.dart joins the collections
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Amounts are whole cents, distances kilometres.

| Collection | Fields |
|---|---|
| `/vehicles` | id, name, plate, kind, driverId, placeId, inWorkshop, odometer, servicedKm, servicedAt, serviceKm, serviceMonths, fuel, tank, payloadKg, papers{} |
| `/drivers` | id, name, phone, licences, licenceUntil, onLeave |
| `/trips` | id, vehicleId, driverId, fromId, toId, departAt, cargo, weightKg, status, startedAt, deliveredAt, receivedBy |
| `/orders` | id, vehicleId, title, createdAt, isService, grounds, status, note, lines[], approvedBy, dueOn, doneAt |
| `/inspections` | id, vehicleId, at, by, failed, note |
| `/fuel` | id, vehicleId, date, litres, cents, odometer, isFull |
| `/safety` | id, driverId, vehicleId, kind, at, coached |
| `/audit` | id, at, actor, text, vehicleId |

A real server should write the audit trail and enforce roles itself. For live tracking, replace
`vehiclePosition` in `domain/trip.dart` with positions from your telematics provider.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Positions are calculated from the trip plan at an average speed. There is no GPS.
- The district, its nine places and its roads are fictional and fixed in code.
- Safety events are sample data; the app does not record driving.
- The tank level after a trip is an estimate from past consumption.
- Roles are a local setting for demonstration, and alerts appear only inside the app.
