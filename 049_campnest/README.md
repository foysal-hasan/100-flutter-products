# CampNest

Campsite booking down to the exact plot, with honest prices, a packing list that knows the site, and a camp kitchen planner.

## Features

**Find and book**
- 12 campsites on a list or an illustrated region map with price pins
- Search by dates with real plot availability, plus filters for price, plot type and eight amenities
- Calendar with nightly prices, closed seasons, full nights and minimum stays
- Interactive site plan: waterfront, tent, campervan and cabin plots
- Itemised quotes: weekend and summer rates, extra guests, pets, extras, 10% off a week

**Manage a stay**
- Change dates or plot and see the price difference before paying
- Cancel under flexible, moderate or strict policies with the refund shown first
- Gate code that appears two days before arrival; no double booking of yourself
- One review per completed stay, lifetime camping totals

**Prepare**
- Packing lists built from your essentials, the plot, the season and missing amenities
- Meal plan per camp day and slot, merged into a shopping list you can copy
- Inbox: gate codes, open packing, free-cancellation deadline, reviews, refunds

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_plots.png" alt="Onboarding plots" width="200"><br><sub>Onboarding plots</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_region_map.png" alt="Region map" width="200"><br><sub>Region map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_dates.png" alt="Dates" width="200"><br><sub>Dates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_campsite.png" alt="Campsite" width="200"><br><sub>Campsite</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_choose_dates.png" alt="Choose dates" width="200"><br><sub>Choose dates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_choose_plot.png" alt="Choose plot" width="200"><br><sub>Choose plot</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_cancel.png" alt="Cancel" width="200"><br><sub>Cancel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_past_trips.png" alt="Past trips" width="200"><br><sub>Past trips</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_packing.png" alt="Packing" width="200"><br><sub>Packing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_packing_list.png" alt="Packing list" width="200"><br><sub>Packing list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_camp_kitchen.png" alt="Camp kitchen" width="200"><br><sub>Camp kitchen</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_shopping_list.png" alt="Shopping list" width="200"><br><sub>Shopping list</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_essentials.png" alt="Essentials" width="200"><br><sub>Essentials</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_saved.png" alt="Saved" width="200"><br><sub>Saved</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_explore_dark.png" alt="Explore dark" width="200"><br><sub>Explore dark</sub></td></tr>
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
  domain/         sites, stay pricing and availability, bookings, packing and meals, search, inbox
  data/           JSON mappers, repositories, seed data
  presentation/   cubits, camp_desk.dart (cross-collection use cases), pages, widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/sites` | id, name, region, about, priceCents, amenities, host, policy, x, y, openMonth, closeMonth, minNights, houseRules, nearby |
| `/occupancy` | id, siteId, plot, checkIn, nights (stays of other guests) |
| `/bookings` | id, siteId, siteName, plot, checkIn, nights, guests, pets, extras, paidCents, code, note, cancelled, refundCents |
| `/saved` | id (campsite id) |
| `/reviews` | id, siteId, author, stars, text, date, bookingId |
| `/gear` | id, name, group, bookingId (empty for essentials), packed |
| `/meals` | id, bookingId, day, slot, name, ingredients |

A production server must re-check availability and price when a booking is posted, and issue the gate code itself.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover pricing, availability, seasons, refunds, gate codes, packing and shopping lists.
Flow tests book a plot and cancel a stay.

## Limitations

- Campsites, hosts and other guests are fictional; availability comes from the sample data.
- No payment is taken and no refund is transferred. Amounts are recorded only.
- Every campsite shares the same 16-plot layout.
