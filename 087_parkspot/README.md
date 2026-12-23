# ParkSpot

Find a car park, hold the exact bay and pay only for the time you use.

## Features

**Find**
- Pannable city plan with a live price pin per car park
- Search, six combinable filters and four sort orders
- Car park page with a bay plan per level, opening hours, height limit, typical busy hours and reviews
- Charging bays for electric cars and step-free bays for badge holders, enforced by vehicle
- Saved car parks

**Park**
- Sessions billed by the started quarter hour with a daily cap
- Best free bay suggested for each vehicle, or pick your own
- Live meter with planned return time, extensions and overtime warnings
- Find my car: bay plan plus your own note
- Several vehicles can be parked at once

**Book ahead**
- Bookings from 30 minutes to 7 days with overlap, opening-hour and bay checks
- Check in from 15 minutes before the start; overtime is billed at the end
- Full refund until an hour before the start, half until the start

**Pay**
- Wallet with top-ups, refunds and a filterable ledger linked to receipts and bookings
- Cards with number and expiry checks; the wallet pays first and the card covers the rest
- Optional automatic top-up
- Monthly passes per car park and plate, with renewals that start when the old pass ends

**Look back**
- Visit history by month with search and vehicle filter, and receipts you can copy
- Insights: spend per car park, average stay, busiest weekday and pass savings
- Updates inbox for sessions, bookings, passes, cards and low balance

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_find.png" alt="Find" width="200"><br><sub>Find</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_car_park.png" alt="Car park" width="200"><br><sub>Car park</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_park_now.png" alt="Park now" width="200"><br><sub>Park now</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_book_ahead.png" alt="Book ahead" width="200"><br><sub>Book ahead</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_parking.png" alt="Parking" width="200"><br><sub>Parking</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_live_session.png" alt="Live session" width="200"><br><sub>Live session</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_receipt.png" alt="Receipt" width="200"><br><sub>Receipt</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_wallet.png" alt="Wallet" width="200"><br><sub>Wallet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_top_up.png" alt="Top up" width="200"><br><sub>Top up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_add_card.png" alt="Add card" width="200"><br><sub>Add card</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_garage.png" alt="Garage" width="200"><br><sub>Garage</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_edit_vehicle.png" alt="Edit vehicle" width="200"><br><sub>Edit vehicle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_monthly_pass.png" alt="Monthly pass" width="200"><br><sub>Monthly pass</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_find_dark.png" alt="Find dark" width="200"><br><sub>Find dark</sub></td></tr>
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
  domain/          car parks, pricing, bookings, sessions, wallet, insights
  data/            JSON mappers, repositories, sample data
  presentation/
    cubits/        preferences and ParkingDesk, the use cases that combine
                   sessions, bookings, passes and payments
    pages/         one file per screen
    widgets/       city plan, bay plan, sheets
```

All money is kept in whole cents. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/lots` | `id, name, address, hourlyCents, dailyCapCents, monthlyPassCents, levels, occupied[], evBays[], accessibleBays[], x, y, opensAt, closesAt, amenities[], busyByHour[], maxHeightCm` |
| `/reviews` | `id, lotId, author, rating, text, at` |
| `/vehicles` | `id, name, plate, kind, colorValue, isElectric, hasBadge, isDefault` |
| `/sessions` | `id, lotId, lotName, bay, plate, hourlyCents, dailyCapCents, start, end, plannedEnd, prepaidCents, hasPass, walletCents, cardCents, cardLabel, note` |
| `/bookings` | `id, lotId, lotName, bay, plate, start, end, paidCents, status, refundedCents` |
| `/wallet_entries` | `id, kind, amountCents, at, detail, referenceId` |
| `/cards` | `id, holder, last4, expiryMonth, expiryYear, isDefault` |
| `/passes` | `id, lotId, lotName, plate, from, until, priceCents` |

Prices, refunds and bay availability must also be checked on the server.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the tariff, refunds, payment splits, opening hours, bay rules, booking
conflicts, passes and card checks. The screenshot tour opens every screen on a large and
a small phone and fails on overflow.

## Limitations

- The city, car parks and your position are fictional. There is no GPS or real map.
- Taken bays come from sample data and do not change by themselves.
- Payments are simulated. No card is charged.
- Reminders appear in the app, not as push notifications.
