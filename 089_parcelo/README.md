# Parcelo

Every parcel on one list, with the next step always clear.

## Features

**Track**
- Paste a code and the carrier is recognised, including its check digit
- List grouped by what matters: needs you, running late, today, tomorrow, coming up
- Parcel page with an illustrated route map, timeline, value and notes
- Calendar of due dates and arrivals
- Finished parcels archive themselves after a time you choose

**Receive**
- Delivery options until the driver sets off: in person, safe place, neighbour or pickup point
- New delivery day after a missed attempt
- Pickup code with a scannable Code 39 barcode, PIN and last collection day

**Send**
- Postage from weight, size, distance and value, with volumetric billing and carrier limits
- Three services compared by price and arrival on working days
- Shipping label to show at the counter
- Address book with a home address used as sender

**Sort things out**
- Claims for lost, damaged or late parcels, open only while the rules allow
- Claim progress, carrier answers and withdrawal
- Carrier ranking by punctuality, arrivals per month and postage spent
- Updates inbox with scans, deadlines, delays and claim decisions
- Undo after every delete

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_parcels.png" alt="Parcels" width="200"><br><sub>Parcels</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_parcel.png" alt="Parcel" width="200"><br><sub>Parcel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_delivery_options.png" alt="Delivery options" width="200"><br><sub>Delivery options</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_collect.png" alt="Collect" width="200"><br><sub>Collect</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_track_a_parcel.png" alt="Track a parcel" width="200"><br><sub>Track a parcel</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_send.png" alt="Send" width="200"><br><sub>Send</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_shipping_label.png" alt="Shipping label" width="200"><br><sub>Shipping label</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_stats.png" alt="Stats" width="200"><br><sub>Stats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_carrier.png" alt="Carrier" width="200"><br><sub>Carrier</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_more.png" alt="More" width="200"><br><sub>More</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_address_book.png" alt="Address book" width="200"><br><sub>Address book</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_edit_address.png" alt="Edit address" width="200"><br><sub>Edit address</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_claims.png" alt="Claims" width="200"><br><sub>Claims</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_claim.png" alt="Claim" width="200"><br><sub>Claim</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_report_a_problem.png" alt="Report a problem" width="200"><br><sub>Report a problem</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_archive.png" alt="Archive" width="200"><br><sub>Archive</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_parcels_dark.png" alt="Parcels dark" width="200"><br><sub>Parcels dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create one.

To try tracking, type `SW482103374` or any 8 to 20 character code.

## Architecture

```
lib/
  core/            REST client, mock server, session, theme, shared widgets
  domain/          carriers and check digits, shipment journey, quotes, claims
  data/            JSON mappers, repositories, pickup points, sample data
  presentation/
    cubits/        persisted preferences
    pages/         one file per screen
    widgets/       route map, barcode, timeline, cards
```

The journey of a parcel is a state machine in `domain/shipment.dart`. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/shipments` | `id, title, carrier, code, party, origin, destination, eta, isOutgoing, valueCents, shippingCents, dropOff, dropOffNote, notes, isArchived, events[]` |
| `/shipments` events | `status, place, time, detail` |
| `/addresses` | `id, name, street, town, postcode, phone, isHome` |
| `/claims` | `id, shipmentId, kind, amountCents, description, status, createdAt, answer` |

With a real carrier feed, append events on the server and let "Check for update" reload
the collection.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover check digits, barcodes, the parcel journey, grouping, archiving, postage,
working days and claim deadlines. The screenshot tour opens every screen on a large and a
small phone and fails on overflow.

## Limitations

- Carriers, towns and prices are fictional. "Check for update" simulates the next scan.
- Labels are not bought from a carrier and no payment is taken.
- Claims stay at their first status until a backend answers them.
- Codes are typed or pasted. The camera is not used.
- Updates appear in the app, not as push notifications.
