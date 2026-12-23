# Museo

Museum companion: an audio guide you can read along with, tours that take the shortest way, timed tickets and a passport of everything you have seen.

## Features

**See and listen**
- 23 works with stories, artists, sizes and generated pictures in eight styles
- Audio guide with seeking, five speeds and a synchronised transcript; tap a sentence to jump
- Wall-number keypad, full-screen zoom, mini player across tabs
- Collection search by title, artist, material or year, with medium, period and sorting

**Find your way**
- Two-floor plan with door-to-door directions and optional step-free routes
- Museum tours and your own: reorder stops, sort them into the shortest order, see the duration
- Live tour mode with directions, narration and progress

**Plan a visit**
- Timed tickets with capacity, closed Mondays and late Fridays, concessions and free children
- Exhibition add-ons, scannable Code 39 barcode, full refund until the day before
- Talks and workshops with limited places and clash detection

**Keep**
- Albums, private notes, passport stamps per room, ticket history
- Inbox for visits, events, closing shows holding your saved works, and nearly finished rooms

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_route.png" alt="Onboarding route" width="200"><br><sub>Onboarding route</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_today.png" alt="Today" width="200"><br><sub>Today</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_exhibition.png" alt="Exhibition" width="200"><br><sub>Exhibition</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_wall_number.png" alt="Wall number" width="200"><br><sub>Wall number</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_collection.png" alt="Collection" width="200"><br><sub>Collection</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_artwork.png" alt="Artwork" width="200"><br><sub>Artwork</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_read_along.png" alt="Read along" width="200"><br><sub>Read along</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_zoom.png" alt="Zoom" width="200"><br><sub>Zoom</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_artist.png" alt="Artist" width="200"><br><sub>Artist</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_map.png" alt="Map" width="200"><br><sub>Map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_directions.png" alt="Directions" width="200"><br><sub>Directions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_tours.png" alt="Tours" width="200"><br><sub>Tours</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_tour_detail.png" alt="Tour detail" width="200"><br><sub>Tour detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_live_tour.png" alt="Live tour" width="200"><br><sub>Live tour</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_make_a_tour.png" alt="Make a tour" width="200"><br><sub>Make a tour</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_book_tickets.png" alt="Book tickets" width="200"><br><sub>Book tickets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_ticket.png" alt="Ticket" width="200"><br><sub>Ticket</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_talks_and_workshops.png" alt="Talks and workshops" width="200"><br><sub>Talks and workshops</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_event.png" alt="Event" width="200"><br><sub>Event</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_my_museum.png" alt="My museum" width="200"><br><sub>My museum</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_passport.png" alt="Passport" width="200"><br><sub>Passport</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  domain/         museum and transcripts, building routes, tours, visits and tickets, inbox
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (audio, live tour, settings), pages, widgets and painters
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/exhibitions` | id, title, intro, essay, curator, roomId, opens, closes, ticketed |
| `/artists` | id, name, born, died, place, bio |
| `/artworks` | id, stop, exhibitionId, roomId, title, artistId, artist, year, medium, material, size, story, style, color, audioSeconds |
| `/rooms` | id, name, floor, kind, rect (left, top, width, height), doors |
| `/tours` | id, title, about, stops, mine |
| `/events` | id, title, kind, about, host, place, start, minutes, capacity, booked, going |
| `/slot_sales` | id, at, sold |
| `/tickets` | id, code, at, adults, concessions, children, paidCents, exhibitionId, cancelled |
| `/albums` | id, name, works |
| `/notes` | id (artwork id), text, date |
| `/seen` | id (artwork id), date |

A production server must issue ticket codes and enforce slot capacity itself.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover routes, tour order, transcripts, opening hours, ticket rules, events and the barcode.
Flow tests use the keypad, finish a tour and refund a ticket.

## Limitations

- Narration is simulated: the player advances a clock and highlights text but makes no sound.
- Artists, works and the museum are fictional; pictures are painted by code.
- No payment is taken and no refund is transferred.
- Directions start from the room you choose. There is no indoor positioning.
