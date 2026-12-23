# Skybound

Flight booking from the first search to the boarding pass, with fares you can read like a calendar.

## Features

**Search**
- One-way and round trips between ten airports, for adults, children and infants in three cabins
- Fare calendar with the cheapest price of every day, marked low, typical or high
- Results with local times and date changes; sort by price, time or departure; filter by stops, airline and departure window
- Low-fare ideas from the chosen airport and recent routes

**Book**
- Light, Standard and Flex fares with their bags, change and refund rules side by side
- Saved travellers with passport checks; ticket types follow the age on the day of travel
- Seat map per flight with suggested seats, companion swaps, paid rows and adults-only exit rows
- Checked bags, priority boarding and paying up to half with miles

**Fly**
- Trips by status with search; every booking shows flights, seats, travellers and payment
- Check-in from 36 hours to 1 hour before departure, then a boarding pass per traveller
- Change a flight with the fee and fare difference shown, or cancel with the exact refund
- Departure boards and live status with gate, delay and position on the globe

**Stay ahead**
- Fare watches with a target price and the fares of the days around it
- Alerts for check-in, delays, fare drops, passports and upcoming trips
- Miles account with tiers, statement and flying statistics

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_fares.png" alt="Onboarding fares" width="200"><br><sub>Onboarding fares</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_book.png" alt="Book" width="200"><br><sub>Book</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_airports.png" alt="Airports" width="200"><br><sub>Airports</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_fare_calendar.png" alt="Fare calendar" width="200"><br><sub>Fare calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_travellers_and_cabin.png" alt="Travellers and cabin" width="200"><br><sub>Travellers and cabin</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_results.png" alt="Results" width="200"><br><sub>Results</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_result_filters.png" alt="Result filters" width="200"><br><sub>Result filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_fares.png" alt="Fares" width="200"><br><sub>Fares</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_passengers.png" alt="Passengers" width="200"><br><sub>Passengers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_seats.png" alt="Seats" width="200"><br><sub>Seats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_extras.png" alt="Extras" width="200"><br><sub>Extras</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_review.png" alt="Review" width="200"><br><sub>Review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_boarding_pass.png" alt="Boarding pass" width="200"><br><sub>Boarding pass</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_change_flight.png" alt="Change flight" width="200"><br><sub>Change flight</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_fare_watch.png" alt="Fare watch" width="200"><br><sub>Fare watch</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_watch_a_route.png" alt="Watch a route" width="200"><br><sub>Watch a route</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_flight_status.png" alt="Flight status" width="200"><br><sub>Flight status</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_status_detail.png" alt="Status detail" width="200"><br><sub>Status detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_miles.png" alt="Miles" width="200"><br><sub>Miles</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_traveller.png" alt="Traveller" width="200"><br><sub>Traveller</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_book_dark.png" alt="Book dark" width="200"><br><sub>Book dark</sub></td></tr>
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
  domain/           airport, flight, fares, seats, traveller, draft, booking, status, miles, notices
  data/             JSON mappers and seed records
  presentation/
    flyer_context.dart    reads that combine several collections
    cubits/               preferences and the booking in progress
    pages/ widgets/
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
| `flights` | id, airline, number, from, to, departs, duration, stops, via, price, aircraft |
| `bookings` | id, legs[{flightId, date, seats[], isCheckedIn}], passengers[{travellerId, name, type}], cabin, family, total, bookedAt, bags, hasPriority, milesUsed, refund |
| `travellers` | id, name, birthDate, passport, passportExpiry, isMe |
| `watches` | id, from, to, date, target, startPrice |

`departs` is in minutes after local midnight and `duration` in minutes. To use live prices and seat maps, replace
`fareOn` in `domain/fares.dart` and `SeatMap.isSold` in `domain/seats.dart` with calls to your API.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`rules_test.dart` covers fares, seats, time zones, refunds and miles. `app_test.dart` books a round trip and checks in.
`screenshots_test.dart` opens every screen on two phone sizes and fails on overflow.

## Limitations

- The backend is simulated on the device. No airline is contacted and no card is charged.
- Fares, sold seats, gates and delays are computed from the flight and date, so they are stable but not real.
- Every flight operates daily, and airports use standard time all year.
- The barcode is decorative and cannot be scanned.
- Airlines are fictional.
