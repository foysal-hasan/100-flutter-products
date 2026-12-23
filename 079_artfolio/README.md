# Artfolio

Make generative art from a seed, hang it in a show, and see it above your sofa.

## Features

**Studio**
- Six drawing systems with hue, density and contrast controls; undo and redo
- Variation grid: breed eight relatives of a picture, generation after generation
- Palette library with fixed inks, plus your own editable palettes
- Recipe codes that redraw the exact same image anywhere
- Publish or keep as draft; edit published works; remix others with credit

**Gallery**
- Everyone and Following feeds with search, style and colour filters, three sort orders
- Likes, comments, artist profiles and remix lineage
- Private collections with notes, drag to reorder and swipe to remove

**Shows and challenges**
- Exhibitions you walk through, work by work, on a coloured wall
- Curate your own: wall text, colour, dates and hanging order (3 to 12 works)
- Weekly challenges whose rules are checked live while you draw; entries ranked by likes

**Prints**
- True-scale room preview for four sizes, four frames and two papers
- Quantity discount, free-shipping threshold and a production timeline
- Free cancellation until printing starts

**You**
- Likes, comments and remixes across your portfolio, by work
- Inbox for comments, remixes, new works, challenge deadlines, results and deliveries

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_show.png" alt="Onboarding show" width="200"><br><sub>Onboarding show</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_gallery.png" alt="Gallery" width="200"><br><sub>Gallery</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_gallery_filters.png" alt="Gallery filters" width="200"><br><sub>Gallery filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_artwork.png" alt="Artwork" width="200"><br><sub>Artwork</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_artwork_details.png" alt="Artwork details" width="200"><br><sub>Artwork details</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_artist.png" alt="Artist" width="200"><br><sub>Artist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_shows.png" alt="Shows" width="200"><br><sub>Shows</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_exhibition.png" alt="Exhibition" width="200"><br><sub>Exhibition</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_exhibition_work.png" alt="Exhibition work" width="200"><br><sub>Exhibition work</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_curate_show.png" alt="Curate show" width="200"><br><sub>Curate show</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_challenge.png" alt="Challenge" width="200"><br><sub>Challenge</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_studio.png" alt="Studio" width="200"><br><sub>Studio</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_variations.png" alt="Variations" width="200"><br><sub>Variations</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_palettes.png" alt="Palettes" width="200"><br><sub>Palettes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_publish.png" alt="Publish" width="200"><br><sub>Publish</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_print_room.png" alt="Print room" width="200"><br><sub>Print room</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_print_checkout.png" alt="Print checkout" width="200"><br><sub>Print checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_print_order.png" alt="Print order" width="200"><br><sub>Print order</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_collections.png" alt="Collections" width="200"><br><sub>Collections</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_liked_works.png" alt="Liked works" width="200"><br><sub>Liked works</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_collection_detail.png" alt="Collection detail" width="200"><br><sub>Collection detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_gallery_dark.png" alt="Gallery dark" width="200"><br><sub>Gallery dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create your own.
In the studio, open Code and paste `AF1-petals-640-128-60-18`.

## Architecture

```
lib/
  app.dart          brand, collections, tabs
  domain/           recipes, artworks, shows, prints, feed query, alerts
  data/             JSON mappers and seed data
  presentation/     cubits (studio, preferences), pages, widgets
  core/             REST client, mock server, account, theme, shared widgets
```

An image is never stored. `ArtRecipe` holds its parameters and `ArtCanvas` paints them.
`Gallery` joins the collections into one read-only view that screens query.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/artworks` | id, title, artistId, style, seed, hue, density, contrast, inks, createdAt, statement, likes, isDraft, parentId, challengeId |
| `/artists` | id, name, city, bio, followers |
| `/likes` | id (artwork id) |
| `/follows` | id (artist id) |
| `/comments` | id, artworkId, authorId, text, createdAt |
| `/folios` | id, name, note, artworkIds |
| `/palettes` | id, name, inks (ground, then four), isMine |
| `/exhibitions` | id, title, statement, curatorId, wall, artworkIds, opensAt, closesAt |
| `/challenges` | id, title, brief, endsAt, styles, hueFrom, hueTo, minimumContrast, maximumDensity |
| `/orders` | id, artworkId, size, paper, frame, quantity, totalCents, placedAt, recipient, address, cancelledAt |

Each collection answers `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Accounts use `/auth/*`.
The signed-in artist has the id `me`; map it to the real user id on your server.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command regenerates `screenshots/`.

## Limitations

- Other artists are fictional and do not react to what you publish.
- Print orders take no payment and nothing is produced. The timeline follows the clock.
- Works cannot be exported as image files; share the recipe code instead.
