# RideWave

Ride hailing with upfront itemised fares, reservations, favourite drivers and a business expense report.

## Features

**Book**
- Search 24 city addresses by name, street or category, or drop a pin on the map
- Four ride types with itemised upfront fares, busy-time pricing and up to two stops
- Live trip: matching, driver approach, driver chat, trip sharing with trusted contacts
- Cancellation is free until the driver is halfway to you, then costs $3

**Reserve**
- Book 30 minutes to 30 days ahead; rides closer than 45 minutes to another are refused
- Edit, cancel with undo, or turn a reservation into an immediate ride

**Trips and drivers**
- History with search, filters, sorting and monthly totals
- Receipts with fare breakdown, tip, rating, rebooking and a business switch
- Driver profiles; favourites are matched first and blocked drivers never

**Money**
- Cards with checksum and expiry validation, cash, and a WaveCash balance with a ledger
- Promo codes with cap, minimum fare, expiry and limited uses
- Six-month insights, spending forecast, monthly budget alerts
- Business expenses per month, copied as CSV

**Help**
- Support requests linked to a trip, one open request per trip, for 30 days
- Inbox built from real data: upcoming rides, ratings, replies, promos, expiring cards, budget

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_reserve.png" alt="Onboarding reserve" width="200"><br><sub>Onboarding reserve</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_choose_ride.png" alt="Choose ride" width="200"><br><sub>Choose ride</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_edit_route.png" alt="Edit route" width="200"><br><sub>Edit route</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_driver_arriving.png" alt="Driver arriving" width="200"><br><sub>Driver arriving</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_on_trip_share.png" alt="On trip share" width="200"><br><sub>On trip share</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_rate_trip.png" alt="Rate trip" width="200"><br><sub>Rate trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_receipt.png" alt="Receipt" width="200"><br><sub>Receipt</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_upcoming.png" alt="Upcoming" width="200"><br><sub>Upcoming</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_reservation.png" alt="Reservation" width="200"><br><sub>Reservation</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_reserve_form.png" alt="Reserve form" width="200"><br><sub>Reserve form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_driver_profile.png" alt="Driver profile" width="200"><br><sub>Driver profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_wallet.png" alt="Wallet" width="200"><br><sub>Wallet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_add_card.png" alt="Add card" width="200"><br><sub>Add card</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_promos.png" alt="Promos" width="200"><br><sub>Promos</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_account.png" alt="Account" width="200"><br><sub>Account</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_expenses.png" alt="Expenses" width="200"><br><sub>Expenses</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_saved_places.png" alt="Saved places" width="200"><br><sub>Saved places</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_edit_place.png" alt="Edit place" width="200"><br><sub>Edit place</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_drop_a_pin.png" alt="Drop a pin" width="200"><br><sub>Drop a pin</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_support_chat.png" alt="Support chat" width="200"><br><sub>Support chat</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_new_request.png" alt="New request" width="200"><br><sub>New request</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_trusted_contacts.png" alt="Trusted contacts" width="200"><br><sub>Trusted contacts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/32_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         pricing, reservations, wallet, support, insights, inbox rules
  data/           JSON mappers, repositories, seed data
  presentation/   cubits, actions (cross-collection use cases), pages, widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/landmarks` | id, name, address, category, x, y |
| `/places` | id, name, address, x, y, kind |
| `/drivers` | id, name, type, vehicle, colour, plate, rating, trips, since, languages, about, favourite, blocked |
| `/rides` | id, pickup, destination, stops, type, driverId, km, minutes, fare, date, paymentId, status, business, rating, tip, compliments, promoCode |
| `/reservations` | id, pickup, destination, type, at, paymentId, note |
| `/promos` | id, code, title, percentOff, capCents, minFareCents, expires, usesLeft, claimed |
| `/payment_methods` | id, kind, brand, last4, expiryMonth, expiryYear, isDefault |
| `/wallet_entries` | id, title, cents, date, rideId |
| `/tickets` | id, rideId, topic, messages, resolved |
| `/contacts` | id, name, phone, autoShare |

All money is integer cents. `fare` holds base, distance, stops, demand, discount and cancellation.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover pricing, promos, reservations, driver matching, cards and the expense CSV.
Flow tests book, cancel and redeem. The screenshot tour also checks every screen at 360x640.

## Limitations

- The city, its map and the address directory are fictional; there is no GPS or geocoder.
- Matching, driver movement and chat replies are simulated on a timer in the app.
- Cards are validated but never charged. Support does not answer new requests by itself.
- Sharing a trip copies a message; the app does not send it or track location live.
