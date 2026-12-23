# RecordBox

Know every record you own, who has borrowed it, what it is worth, and when it last played.

## Features

**Crate**
- Grid or list with search across titles, artists, labels and songs
- Filters for genre, decade, shelf and availability; four sort orders with shop filing rules
- Pressing details, disc and sleeve grades on the Goldmine scale, track lists and notes
- Warns before you add or want a record you already own
- Shelves with capacity limits, drawn as spines

**Turntable**
- A deck that follows the needle through each track, side by side
- Logs spins over a minute, with sides and playing time
- Suggests records you have neglected, by genre
- Cleaning reminders per record and stylus wear in hours

**Wantlist**
- Set a top price with shipping and a lowest grade
- Copies for sale are ranked by whether they fit your terms
- "I bought this" fills in the record and clears the want

**Loans and sales**
- Lend with a due date, extend by a week, see late returns
- Sales with fees and profit; undo puts the record back

**Insights**
- Collection value over twelve months, by genre, and against what you paid
- Most played and most valuable records
- Inventory export as CSV for insurance

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_turntable.png" alt="Onboarding turntable" width="200"><br><sub>Onboarding turntable</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_crate.png" alt="Crate" width="200"><br><sub>Crate</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_crate_list.png" alt="Crate list" width="200"><br><sub>Crate list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_crate_filters.png" alt="Crate filters" width="200"><br><sub>Crate filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_record.png" alt="Record" width="200"><br><sub>Record</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_record_details.png" alt="Record details" width="200"><br><sub>Record details</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_artist.png" alt="Artist" width="200"><br><sub>Artist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_record_form.png" alt="Record form" width="200"><br><sub>Record form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_sell_record.png" alt="Sell record" width="200"><br><sub>Sell record</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_turntable.png" alt="Turntable" width="200"><br><sub>Turntable</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_turntable_playing.png" alt="Turntable playing" width="200"><br><sub>Turntable playing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_listening_history.png" alt="Listening history" width="200"><br><sub>Listening history</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_stylus.png" alt="Stylus" width="200"><br><sub>Stylus</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_wantlist.png" alt="Wantlist" width="200"><br><sub>Wantlist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_want_detail.png" alt="Want detail" width="200"><br><sub>Want detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_want_form.png" alt="Want form" width="200"><br><sub>Want form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_loans.png" alt="Loans" width="200"><br><sub>Loans</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_loan_form.png" alt="Loan form" width="200"><br><sub>Loan form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_shelves.png" alt="Shelves" width="200"><br><sub>Shelves</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_shelf.png" alt="Shelf" width="200"><br><sub>Shelf</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_sales.png" alt="Sales" width="200"><br><sub>Sales</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_crate_dark.png" alt="Crate dark" width="200"><br><sub>Crate dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create your own.

## Architecture

```
lib/
  app.dart          brand, collections, tabs
  domain/           records and grades, listening, loans and sales, queries, alerts
  data/             JSON mappers and seed data
  presentation/     cubits (turntable, preferences), pages, widgets
  core/             REST client, mock server, account, theme, shared widgets
```

`Crate` joins the collections into one read-only view that screens query.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/records` | id, title, artist, label, catalogue, genre, year, format, color, media, sleeve, mintCents, paidCents, acquiredAt, shelfId, tracks[side, title, seconds], notes, cleanedAt |
| `/shelves` | id, name, capacity |
| `/spins` | id, recordId, at, sides, seconds |
| `/styli` | id, name, fittedAt, lifeHours, priorHours |
| `/loans` | id, recordId, borrower, lentAt, dueAt, returnedAt, note |
| `/wants` | id, title, artist, genre, year, color, maxCents, minimumMedia, isPriority, notes |
| `/listings` | id, wantId, seller, priceCents, shippingCents, media, sleeve, listedAt |
| `/sales` | id, title, artist, color, genre, year, paidCents, soldCents, feesCents, soldAt, buyer |

Each collection answers `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Accounts use `/auth/*`.
To show real copies for sale, have your server fill `/listings` from a marketplace.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command regenerates `screenshots/`.

## Limitations

- The turntable keeps time but plays no audio.
- Records, sellers and listings are fictional. Buying happens outside the app.
- Values come from the mint price you enter and the grades, not from market data.
- Covers are painted from the title and colour; photos are not supported.
- Changing the currency sign does not convert amounts.
