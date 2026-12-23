# RailMate

Train travel from the first search to the money back: a planner that knows its connections, live trains and a wallet for tickets and passes.

## Features

**Plan**
- Journey planner over four lines with real transfers, your own changing time and only useful alternatives
- Earlier and later trains, direct only, sort by departure, speed or changes
- Journey page with every stop, platform, change and the route on the network map
- Saved routes with their next three trains, and recent searches

**Buy**
- Advance, Off-peak and Anytime tickets with rush-hour and same-day rules, in two classes, for adults and children
- Discount cards applied automatically
- Seats suggested by preference, or picked from the coach plan, one reservation per train
- Season passes with a break-even calculator and gapless renewal; a valid pass makes the ticket free

**Travel**
- Departure board per station with expected times and platforms
- Live train page with the position between stops
- Interactive network map with line status and station pages
- Tickets with code, live trains and seats

**Afterwards**
- Hand tickets back until departure, with the fee of the fare
- Delay compensation of 25, 50 or 100 percent, missed connections included, for 28 days
- Notifications for late trains, open claims, delayed commutes and passes that end
- Insights: CO2 saved, distance, spending per month, punctuality and favourite stations

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_delays.png" alt="Onboarding delays" width="200"><br><sub>Onboarding delays</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_stations.png" alt="Stations" width="200"><br><sub>Stations</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_results.png" alt="Results" width="200"><br><sub>Results</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_journey.png" alt="Journey" width="200"><br><sub>Journey</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_seats.png" alt="Seats" width="200"><br><sub>Seats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_departures.png" alt="Departures" width="200"><br><sub>Departures</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_train.png" alt="Train" width="200"><br><sub>Train</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_station.png" alt="Station" width="200"><br><sub>Station</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_network_map.png" alt="Network map" width="200"><br><sub>Network map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_wallet.png" alt="Wallet" width="200"><br><sub>Wallet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_ticket.png" alt="Ticket" width="200"><br><sub>Ticket</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_delay_claim.png" alt="Delay claim" width="200"><br><sub>Delay claim</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_passes.png" alt="Passes" width="200"><br><sub>Passes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_renew_pass.png" alt="Renew pass" width="200"><br><sub>Renew pass</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_edit_route.png" alt="Edit route" width="200"><br><sub>Edit route</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_notifications.png" alt="Notifications" width="200"><br><sub>Notifications</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_plan_dark.png" alt="Plan dark" width="200"><br><sub>Plan dark</sub></td></tr>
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
  domain/           network, journey (planner), fares, seats, ticket, pass, live, insights, notices
  data/             JSON mappers, the timetable and seed records
  presentation/
    rail_context.dart     lookups and helpers shared by the screens
    cubits/ pages/ widgets/
```

Dependencies point inward: presentation to domain, data to domain. Rules live in `domain/` and are unit tested.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Each collection needs `GET /c`, `POST /c`, `PUT /c/:id` and `DELETE /c/:id`; authentication uses `/auth/*`.
Times are minutes after midnight, money is in cents.

| Collection | Fields |
|---|---|
| `stations` | id, name, x, y, label, facilities[] |
| `lines` | id, name, color, stationIds[] |
| `trains` | id, name, lineId, weekdaysOnly, stops[{stationId, minutes, platform}] |
| `tickets` | id, legs[{trainId, from, to, coach, seats[]}], date, type, coachClass, cents, boughtAt, adults, children, passId, refundCents, claimCents |
| `passes` | id, from, to, kind, start, cents |
| `routes` | id, name, from, to, minutes, days[] |

For real delays, replace `LiveTrain.delayOf` in `domain/live.dart` with your live feed.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`rules_test.dart` covers the planner, fares, delays, refunds, passes and seats. `app_test.dart` buys a ticket and claims for a delay.
`screenshots_test.dart` opens every screen on two phone sizes and fails on overflow.

## Limitations

- The backend is simulated on the device. No card is charged and no claim leaves the phone.
- Delays, taken seats and how busy a train is are computed from the train and date, so they are stable but not real.
- The planner covers one day; journeys do not continue past the last train.
- The ticket code is decorative and cannot be scanned.
- Stations, lines and trains are fictional.
