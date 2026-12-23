# Stayza

Home rentals with the parts guests worry about up front: the full price, the refund terms and how to get in.

## Features

**Find**
- Search by place, dates and party size; only homes that are free on every night appear
- Filters for price, bedrooms, amenities, pets and easy cancellation; sort by price or rating
- Listing pages with an illustrated tour, facts, amenities, area map, house rules and the next free dates
- Reviews with a star breakdown, search and sorting; host profiles with all their homes
- Named wishlists: create, rename, delete with undo, and a list of recently viewed homes

**Book**
- Availability calendar with taken nights, minimum stays and same-day changeovers
- Party of adults, children, infants and pets checked against the house rules
- Weekly discount or promo code, whichever is worth more, in a full price breakdown
- Pay everything now, or half now and the rest two weeks before check-in

**Stay**
- Trip page with dates, receipt, balance and messages; address and door code unlock 48 hours before arrival
- Change dates with the price difference shown, until 48 hours before check-in
- Cancel with the exact refund shown first, under flexible, moderate and strict policies
- Write and edit a review for 14 days after check-out

**Keep in touch**
- Chat with hosts. Questions about check-in, pets, amenities or refunds get an instant answer from the listing
- Notifications for door codes, balances, refund deadlines, open reviews and unread messages

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_homes.png" alt="Onboarding homes" width="200"><br><sub>Onboarding homes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_listing.png" alt="Listing" width="200"><br><sub>Listing</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_photo_tour.png" alt="Photo tour" width="200"><br><sub>Photo tour</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_reviews.png" alt="Reviews" width="200"><br><sub>Reviews</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_host.png" alt="Host" width="200"><br><sub>Host</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_confirmed.png" alt="Confirmed" width="200"><br><sub>Confirmed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_wishlists.png" alt="Wishlists" width="200"><br><sub>Wishlists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_wishlist.png" alt="Wishlist" width="200"><br><sub>Wishlist</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_trip.png" alt="Trip" width="200"><br><sub>Trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_change_dates.png" alt="Change dates" width="200"><br><sub>Change dates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_cancel_stay.png" alt="Cancel stay" width="200"><br><sub>Cancel stay</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_write_review.png" alt="Write review" width="200"><br><sub>Write review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_messages.png" alt="Messages" width="200"><br><sub>Messages</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_chat.png" alt="Chat" width="200"><br><sub>Chat</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_notifications.png" alt="Notifications" width="200"><br><sub>Notifications</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_explore_dark.png" alt="Explore dark" width="200"><br><sub>Explore dark</sub></td></tr>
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
  domain/           listing, availability, pricing, cancellation, booking, review,
                    search, wishlist, conversation, notices
  data/             JSON mappers and seed records
  presentation/
    stay_context.dart     use cases that touch several collections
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
| `listings` | id, title, city, country, type, host, nightly, cleaningFee, guests, bedrooms, beds, baths, amenities[], color, about, neighbourhood, address, policy, minNights, checkInHour, checkOutHour, petsAllowed, blocked[{from, to}] |
| `bookings` | id, listingId, checkIn, checkOut, guests, infants, pets, total, code, promo, bookedAt, paidCents, refundCents |
| `reviews` | id, listingId, author, rating, text, date, bookingId, reply |
| `wishlists` | id, name, listingIds[] |
| `conversations` | id, listingId, unread, messages[{id, text, at, fromHost, isAutomatic}] |

A production server must repeat the availability and price checks when it accepts a booking.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`rules_test.dart` covers pricing, availability, refunds and search. `app_test.dart` books and cancels a stay.
`screenshots_test.dart` opens every screen on two phone sizes and fails on overflow.

## Limitations

- The backend is simulated on the device. No payment is taken and no refund is sent.
- Hosts do not reply by themselves; only instant answers are generated, from the listing's details.
- Homes and rooms are illustrations, and the area map is schematic.
- Door codes are derived from the booking code and open nothing.
- Homes, hosts and reviews are fictional.
