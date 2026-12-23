# TableVine

Restaurant reservations for people who plan evenings: real availability, table alerts, ticketed nights and a dining diary.

## Features

**Find a table**
- 12 restaurants with illustrated scenes, menus, seating areas, house rules and reviews
- Search by date, time and party size; the closest free times appear on every card
- Filter by area, cuisine, price, outdoor tables and cancellation fee

**Book**
- Availability per table: seats, sitting length, other guests, closing days and tables held back until 48 hours before
- Choose where to sit, who comes along and the occasion. Dietary needs of the whole table are added up for the kitchen
- Warns when a new table overlaps with an existing booking
- Clear cancellation terms with a deadline, and the exact fee before you cancel

**Manage**
- Move a booking to another time or party size until two hours before
- Table alerts watch a fully booked evening and offer the tables that open up
- Ticketed evenings with limited seats, prepaid tickets and partial refunds

**Remember**
- Diary with rating, best dish, bill per person and notes; evenings per month and favourite cuisine
- Address book with allergies, wish list with private notes
- Inbox with reminders, free-cancellation deadlines, open tables and diary prompts
- Settings for usual party, arrival time, terrace preference and reminder lead time

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_alerts.png" alt="Onboarding alerts" width="200"><br><sub>Onboarding alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_restaurants.png" alt="Restaurants" width="200"><br><sub>Restaurants</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_search_table.png" alt="Search table" width="200"><br><sub>Search table</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_restaurant.png" alt="Restaurant" width="200"><br><sub>Restaurant</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_restaurant_menu.png" alt="Restaurant menu" width="200"><br><sub>Restaurant menu</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_choose_time.png" alt="Choose time" width="200"><br><sub>Choose time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_booking_details.png" alt="Booking details" width="200"><br><sub>Booking details</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_booking_confirmed.png" alt="Booking confirmed" width="200"><br><sub>Booking confirmed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_evenings.png" alt="Evenings" width="200"><br><sub>Evenings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_evening.png" alt="Evening" width="200"><br><sub>Evening</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_bookings.png" alt="Bookings" width="200"><br><sub>Bookings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_wish_list.png" alt="Wish list" width="200"><br><sub>Wish list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_diary.png" alt="Diary" width="200"><br><sub>Diary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_diary_entry.png" alt="Diary entry" width="200"><br><sub>Diary entry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_guests.png" alt="Guests" width="200"><br><sub>Guests</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_guest_form.png" alt="Guest form" width="200"><br><sub>Guest form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_explore_dark.png" alt="Explore dark" width="200"><br><sub>Explore dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. New accounts can be created too.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         availability, bookings and fees, alerts, events, guests, diary stats, inbox
  data/           JSON mappers, repositories and seed data
  presentation/
    cubits/       preferences and the current table search
    pages/        one file per screen
    widgets/      cards, sheets, painted scenes
```

Rules live in `domain/` as pure Dart. `Clock.now` is the single source of time, so tests can pin it.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

All amounts are integer cents. Dates are ISO 8601.

| Collection | Fields |
|---|---|
| `/venues` | id, name, cuisine, area, about, chef, dressCode, rating, reviewCount, priceLevel, color, scene, closedWeekdays[], servesLunch, depositPerGuest, freeCancelHours, seating[] (name, isOutdoor, tables[]), menu[] (course, name, detail, price), reviews[] (author, stars, daysAgo, text), isSaved, privateNote |
| `/bookings` | id, reference, venueId, venueName, at, minutes, party, area, createdAt, occasion, note, guestIds[], depositPerGuest, freeCancelHours, eventId, eventTitle, prepaid, cancelledAt, fee |
| `/events` | id, venueId, title, summary, programme[], at, minutes, price, capacity, sold |
| `/guests` | id, name, needs[], note |
| `/alerts` | id, venueId, day, party, fromHour, toHour, createdAt |
| `/visits` | id, bookingId, venueId, at, party, stars, spent, bestDish, note |

Replace `_tableDay` in `domain/availability.dart` with occupancy from your server.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`test/domain_test.dart` covers table fitting, held tables, fees, overlaps, seat limits, alerts and statistics. The
screenshot tour opens every screen at 390x844 and 360x640 and fails on overflow.

## Limitations

- Tables taken by other guests are generated from the venue and date. They are stable but not real.
- Alerts are checked while the app is open. There are no push notifications.
- Deposits and tickets are calculated and recorded, but nothing is charged.
- Restaurants do not receive bookings in demo mode.
