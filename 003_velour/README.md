# Velour

A fashion house in your pocket: build looks, try pieces at home for a week, and see what every wear really costs.

## Features

**Shop**
- Full-screen lookbook by collection, plus a searchable shop with category, size and sort filters
- Colour swatches that repaint the garment, sizes suggested from your measurements, last-piece hints
- Tailoring per piece in the bag

**Try at home**
- Send up to four pieces, one box at a time, nothing to pay up front
- Seven days to decide per piece; pay only for what stays
- A reminder two days before the deadline; undecided pieces count as kept

**Looks**
- Visual outfit builder with slots for outerwear, dress or separates, shoes and bag
- Colour harmony advice and a list of what you own and what is missing
- Occasions, styling notes, edit, delete with undo

**Wardrobe**
- Fills itself from purchases and kept trial pieces
- Cost per wear, wear history by month, pieces you have forgotten
- Week planner: assign a look to a day, mark it worn and every owned piece is counted

**Styling**
- Three stylists with their own working days and free times
- Book, reschedule or cancel until 24 hours before, attach a look to discuss

**Orders**
- Cancel before preparation, sooner when tailoring is involved
- 14-day returns with exact refunds, tailored pieces excluded
- Address book, saved pieces and an inbox for trials, deliveries and appointments

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_lookbook.png" alt="Lookbook" width="200"><br><sub>Lookbook</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_shop.png" alt="Shop" width="200"><br><sub>Shop</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_garment.png" alt="Garment" width="200"><br><sub>Garment</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_measurements.png" alt="Measurements" width="200"><br><sub>Measurements</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_week_plan.png" alt="Week plan" width="200"><br><sub>Week plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_looks.png" alt="Looks" width="200"><br><sub>Looks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_look.png" alt="Look" width="200"><br><sub>Look</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_look_editor.png" alt="Look editor" width="200"><br><sub>Look editor</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_piece_picker.png" alt="Piece picker" width="200"><br><sub>Piece picker</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_wardrobe.png" alt="Wardrobe" width="200"><br><sub>Wardrobe</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_wardrobe_piece.png" alt="Wardrobe piece" width="200"><br><sub>Wardrobe piece</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_bag.png" alt="Bag" width="200"><br><sub>Bag</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_order_placed.png" alt="Order placed" width="200"><br><sub>Order placed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_client_file.png" alt="Client file" width="200"><br><sub>Client file</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_saved_pieces.png" alt="Saved pieces" width="200"><br><sub>Saved pieces</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_trial_box.png" alt="Trial box" width="200"><br><sub>Trial box</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_trial_decision.png" alt="Trial decision" width="200"><br><sub>Trial decision</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_styling.png" alt="Styling" width="200"><br><sub>Styling</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_booking.png" alt="Booking" width="200"><br><sub>Booking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_appointment.png" alt="Appointment" width="200"><br><sub>Appointment</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_addresses.png" alt="Addresses" width="200"><br><sub>Addresses</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_address_form.png" alt="Address form" width="200"><br><sub>Address form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_lookbook_dark.png" alt="Lookbook dark" width="200"><br><sub>Lookbook dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/32_week_plan_dark.png" alt="Week plan dark" width="200"><br><sub>Week plan dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Client code: `ATELIER`.

## Architecture

```
lib/
  core/            REST client, mock server, account, theme, widgets
  domain/          garment, look, wardrobe, order, bag, appointment, measurements, notice
  data/            JSON mappers and seed/
  presentation/
    cubits/        bag and house preferences
    house_desk.dart  use cases that touch several collections
    pages/  widgets/
```

The wardrobe is derived from orders and wears instead of being stored twice. Rules live in `domain/` as pure Dart. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/garments` | id, name, collection, cut, price, colours {name: hex}, stock {size: pieces}, headline, description, fabric, care |
| `/bag` | id, garmentId, name, colour, size, unitPrice, tailored |
| `/orders` | id, kind (purchase, trial), placedAt, lines, discount, shipping, recipient, address, cancelledAt, returned, returnedAt |
| `/looks` | id, name, occasion, note, pieces {slot: {garmentId, colour}} |
| `/planned_looks` | id (yyyy-MM-dd), lookId, worn |
| `/wears` | id, itemId (garment and colour), day |
| `/measurements` | id, bust, waist, hip, shoe |
| `/stylists` | id, name, speciality, bio, languages, worksOn, busyHours |
| `/appointments` | id, stylistId, service, place, startsAt, note, lookId, cancelledAt |
| `/saved` | id (garment id) |
| `/addresses` | id, label, recipient, street, city, postcode, isDefault |

Each collection uses `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the trial, purchase and booking flows, and the screenshot tour opens every screen on two phone sizes.

## Limitations

- The house, its collections, stylists and address are fictional.
- Payment is not integrated; purchases are on invoice and trial charges are only calculated.
- Order status follows the clock. Stylist calendars are sample data and video links are not created.
- Garments are illustrations, not photographs.
- Messages appear in the in-app inbox only; there are no push notifications.
