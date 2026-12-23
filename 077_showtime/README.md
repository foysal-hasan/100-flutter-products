# ShowTime

Find a film, grab the best seats together, and skip the snack queue.

## Features

**Discover**
- Poster carousel, today's programme at your home cinema and a coming-soon shelf
- Search films, directors and cast; filter by genre, family friendly or saved; four sort orders
- Film pages with cast and crew, linked filmographies, ratings and reviews
- Save upcoming films and hear about it when they open

**Book**
- A week of showtimes across five cinemas, by day and format
- Seat maps per format, "best seats for N", premium rows and wheelchair spaces
- Warns when a selection strands a single seat or overlaps another booking
- Adult, student, senior and child fares; no child tickets for R-rated films
- Matinee and Tuesday offers, format surcharges, snack pre-order
- Promo codes with minimum spend and expiry; saved cards with checksum validation

**After booking**
- Ticket with entry code, itemised receipt and links to film and cinema
- Cancellation with a refund until two hours before the film
- Reviews open only after you have seen the film; spoilers stay covered

**Rewards and recap**
- Points, Silver and Gold tiers, and rewards redeemed at checkout
- Year in film: hours, visits by month, genres and favourite cinema
- Inbox with reminders, openings, review prompts and claimable rewards

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_seats.png" alt="Onboarding seats" width="200"><br><sub>Onboarding seats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_tonight.png" alt="Tonight" width="200"><br><sub>Tonight</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_tonight_programme.png" alt="Tonight programme" width="200"><br><sub>Tonight programme</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_films.png" alt="Films" width="200"><br><sub>Films</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_film_detail.png" alt="Film detail" width="200"><br><sub>Film detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_person.png" alt="Person" width="200"><br><sub>Person</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_reviews.png" alt="Reviews" width="200"><br><sub>Reviews</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_showtimes.png" alt="Showtimes" width="200"><br><sub>Showtimes</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_seats.png" alt="Seats" width="200"><br><sub>Seats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_order.png" alt="Order" width="200"><br><sub>Order</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_booked.png" alt="Booked" width="200"><br><sub>Booked</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_cinemas.png" alt="Cinemas" width="200"><br><sub>Cinemas</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_cinema_detail.png" alt="Cinema detail" width="200"><br><sub>Cinema detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_tickets.png" alt="Tickets" width="200"><br><sub>Tickets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_year_in_film.png" alt="Year in film" width="200"><br><sub>Year in film</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_review_form.png" alt="Review form" width="200"><br><sub>Review form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_rewards.png" alt="Rewards" width="200"><br><sub>Rewards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_payment_cards.png" alt="Payment cards" width="200"><br><sub>Payment cards</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_tonight_light.png" alt="Tonight light" width="200"><br><sub>Tonight light</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create your own.
Promo codes to try: `MOVIE10`, `FULLHOUSE`, `SUMMER` (expired).

## Architecture

```
lib/
  app.dart          brand, collections, tabs
  domain/           seating, pricing, loyalty, tickets, alerts, search
  data/             JSON mappers and seed data
  presentation/     cubits (booking, preferences), pages, widgets
  core/             REST client, mock server, account, theme, shared widgets
```

`BoxOffice` joins the collections into one read-only view that screens query.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/movies` | id, title, genre, minutes, rating, ratingCount, certificate, synopsis, color, scene, director, cast[name, role], releaseDate |
| `/cinemas` | id, name, address, kilometres, color, amenities |
| `/screenings` | id, movieId, cinemaId, screen, format, startsAt |
| `/snacks` | id, name, detail, category, cents |
| `/tickets` | id, code, screeningId, movieId, cinemaId, screen, format, startsAt, minutes, seats, fares, snacks, totalCents, feeCents, pointsEarned, pointsSpent, cardLabel, bookedAt, cancelledAt, refundCents |
| `/reviews` | id, movieId, author, stars, text, createdAt, isMine, hasSpoilers |
| `/watchlist` | id (film id), addedAt |
| `/rewards` | id, name, detail, points, kind, snackId |
| `/promos` | id (the code), detail, percent, minimumCents, expiresAt |
| `/cards` | id, nickname, lastFour, expiryMonth, expiryYear, isDefault |

Each collection answers `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Accounts use `/auth/*`.
A real server must also reserve seats and price orders itself.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command regenerates `screenshots/`.

## Limitations

- Films, cinemas and people are fictional. Posters are painted in code.
- Payment is simulated: no processor is connected and no money moves.
- Seats sold to other people are generated per screening, not live.
- The entry code is a pattern for display and does not scan.
- Reminders appear in the inbox only; there are no push notifications.
