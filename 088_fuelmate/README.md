# FuelMate

A vehicle log that tells you what your car really costs, and what it needs next.

## Features

**Fuel and charging**
- Fill-ups with date, odometer, station and notes; type any two of amount, price and total
- True full-to-full consumption that handles partial fills and missed entries
- Remaining range estimate, best and thirstiest tank, tailpipe CO2
- Electric cars log kWh and chargers with matching units

**Costs**
- Expenses in seven categories, plus fuel and service, on one searchable timeline
- Monthly budget per vehicle with a warning at 80 percent
- Cost per kilometre, six-month and yearly totals, category breakdown
- Station comparison with average, latest and historic prices

**Maintenance**
- Reminders by distance, by time, or whichever comes first
- Expected due month based on how far you drive each day
- Service visits with cost, workshop and notes; completing one restarts its reminder
- Documents such as insurance and inspection with expiry warnings

**Trips**
- Logbook with business, commute and private trips
- Odometer ranges are checked for overlaps
- Business claim at your own rate, and CSV copy

**Garage**
- Several vehicles, each with its own log, alerts and lifetime numbers
- Odometer readings that contradict earlier entries are rejected
- Alerts inbox across all vehicles
- Metric, km/L, US and UK units; five currencies

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_dashboard.png" alt="Dashboard" width="200"><br><sub>Dashboard</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_log_menu.png" alt="Log menu" width="200"><br><sub>Log menu</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_new_fill_up.png" alt="New fill up" width="200"><br><sub>New fill up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_new_expense.png" alt="New expense" width="200"><br><sub>New expense</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_log.png" alt="Log" width="200"><br><sub>Log</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_fill_up.png" alt="Fill up" width="200"><br><sub>Fill up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_service_visit.png" alt="Service visit" width="200"><br><sub>Service visit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_service.png" alt="Service" width="200"><br><sub>Service</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_mark_done.png" alt="Mark done" width="200"><br><sub>Mark done</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_new_reminder.png" alt="New reminder" width="200"><br><sub>New reminder</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_stats.png" alt="Stats" width="200"><br><sub>Stats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_garage.png" alt="Garage" width="200"><br><sub>Garage</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_vehicle.png" alt="Vehicle" width="200"><br><sub>Vehicle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_edit_vehicle.png" alt="Edit vehicle" width="200"><br><sub>Edit vehicle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_edit_document.png" alt="Edit document" width="200"><br><sub>Edit document</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_edit_trip.png" alt="Edit trip" width="200"><br><sub>Edit trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_station_prices.png" alt="Station prices" width="200"><br><sub>Station prices</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_station.png" alt="Station" width="200"><br><sub>Station</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_dashboard_dark.png" alt="Dashboard dark" width="200"><br><sub>Dashboard dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create one.

## Architecture

```
lib/
  core/            REST client, mock server, session, theme, shared widgets
  domain/          fuel segments, costs, service rules, trips, odometer, units
  data/            JSON mappers, repositories, sample data
  presentation/
    cubits/        preferences and VehicleView, the computed picture of one vehicle
    pages/         one file per screen
    widgets/       gauge, log tiles, form fields
```

Kilometres, litres and whole cents are stored; units are converted only on screen.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/vehicles` | `id, name, plate, model, year, startOdometer, capacity, fuel, body, colorValue` |
| `/fillups` | `id, vehicleId, date, odometer, amount, totalCents, station, isFull, missedPrevious, notes` |
| `/expenses` | `id, vehicleId, category, cents, date, note` |
| `/service_tasks` | `id, vehicleId, title, intervalKm, intervalMonths, lastOdometer, lastDate` |
| `/service_records` | `id, vehicleId, taskId, title, date, odometer, cents, workshop, notes` |
| `/trips` | `id, vehicleId, date, from, to, startOdometer, endOdometer, purpose, notes` |
| `/documents` | `id, vehicleId, kind, number, issuer, expiresOn` |

`amount` is litres, or kWh for electric vehicles.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover consumption segments, range, price solving, odometer conflicts, service
intervals, trip overlaps, unit conversion and budgets. The screenshot tour opens every
screen on a large and a small phone and fails on overflow.

## Limitations

- Range is an estimate from your average consumption, not a sensor reading.
- Station prices are what you paid. There is no live price feed.
- Alerts appear in the app, not as push notifications.
- Documents store dates and numbers only, without a scan.
- Changing the currency changes the symbol and does not convert amounts.
