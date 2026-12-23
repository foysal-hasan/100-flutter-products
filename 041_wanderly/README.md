# Wanderly

A trip planner that keeps the itinerary, the bookings and the shared bill of every journey in one place.

## Features

**Plan**
- Trips with dates, budget, currency and travellers; edit, duplicate, share as text or delete with undo
- Day-by-day timeline that merges activities with flights, trains, tours and tables
- Overlap detection, and new activities start in the next free slot of the day
- Shortening a trip moves later activities to the new last day after confirmation

**Discover**
- Twelve illustrated destination guides with sights, best months, typical cost and local tips
- Search by city, country or sight; filter by style, month, daily cost and saved places
- Add a sight straight to a planned trip, prefilled with its length and price

**Bookings**
- One wallet for flights, stays, trains, tours and tables with codes, addresses and notes
- Free-cancellation windows: cancelling in time refunds the expense, cancelling late does not
- Marking a booking paid adds it to the trip spending

**Money**
- Expenses in ten currencies with an editable rate, split between any travellers to the cent
- Budget used, daily allowance, spending per category against the itinerary, CSV export
- Settle up with the fewest repayments

**Around the trip**
- Packing lists by group with suggestions for the length and style of the trip
- Travel journal with a page and a mood per day
- Alerts for departures, refund deadlines, unpaid bookings, overlaps, budgets, open debts and passports that expire within six months of return
- Travel insights: countries, days away per month, spending by category, records

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_split.png" alt="Onboarding split" width="200"><br><sub>Onboarding split</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_trip_detail.png" alt="Trip detail" width="200"><br><sub>Trip detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_add_activity.png" alt="Add activity" width="200"><br><sub>Add activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_trip_packing.png" alt="Trip packing" width="200"><br><sub>Trip packing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_travellers.png" alt="Travellers" width="200"><br><sub>Travellers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_new_trip.png" alt="New trip" width="200"><br><sub>New trip</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_explore_filters.png" alt="Explore filters" width="200"><br><sub>Explore filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_destination.png" alt="Destination" width="200"><br><sub>Destination</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_bookings.png" alt="Bookings" width="200"><br><sub>Bookings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_edit_booking.png" alt="Edit booking" width="200"><br><sub>Edit booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_spending.png" alt="Spending" width="200"><br><sub>Spending</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_all_expenses.png" alt="All expenses" width="200"><br><sub>All expenses</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_add_expense.png" alt="Add expense" width="200"><br><sub>Add expense</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_trips_dark.png" alt="Trips dark" width="200"><br><sub>Trips dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. The sign-in form is filled in for you.

## Architecture

```
lib/
  app.dart          composition root: brand, onboarding, providers, tabs
  core/             REST client, mock server, session, theme, shared widgets
  domain/           trip, booking, expense (ledger), planner, alerts, travel_stats
  data/             JSON mappers and seed records
  presentation/
    travel_context.dart   use cases that touch several collections
    cubits/ pages/ widgets/
```

Dependencies point inward: presentation to domain, data to domain. Rules live in `domain/` and are unit tested.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Each collection needs `GET /c`, `POST /c`, `PUT /c/:id` and `DELETE /c/:id`; authentication uses `/auth/*`.

| Collection | Fields |
|---|---|
| `trips` | id, title, place, start, days, budget, currency, style, color, destinationId, activities[], packing[], companions[], journal[] |
| `trips.activities[]` | id, day, minutes, duration, title, kind, cost, note, done |
| `bookings` | id, tripId, kind, title, provider, code, start, end, cost, cancelBy, paid, cancelled, address, note |
| `expenses` | id, tripId, title, category, cents, currency, rate, date, paidBy, sharedBy[], isRepayment |
| `destinations` | id, name, country, style, about, dailyCost, color, bestMonths[], currency, language, tip, saved, places[] |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`rules_test.dart` covers the domain rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens every screen on two phone sizes and fails on overflow.

## Limitations

- The backend is simulated on the device. Travellers are names on a trip, not linked accounts.
- Exchange rates are fixed reference values; each expense lets you enter the rate you paid.
- Alerts appear inside the app. There are no push notifications.
- Bookings are records. Nothing is reserved, paid or cancelled with a provider.
- Destination guides and businesses are fictional samples.
