# Plantora

A plant shop that keeps looking after what it sells: placement advice before you buy, a care schedule after it arrives, and a 14-day healthy-arrival guarantee.

## Features

**Care**
- Watering, feeding, misting and repotting dates per plant, adjusted for season, light and pot size
- Tick off one plant or water everyone at once, postpone by swiping, undo anything
- Feeding and repotting pause in winter; choose the northern or southern half of the world
- Care log with eight-week chart, on-time rate and filters

**Garden**
- Your plants on wooden shelves, grouped by space, with the next task under each
- Spaces with light and humidity; every species gets a match score per space
- Journal with height, health and notes, and a growth chart
- Plant doctor that ranks causes using the plant's own watering history and spot
- Holiday planner that lists who needs water and copies instructions for a friend

**Shop**
- 16 species and 8 supplies; filter by care level, available light, pet safety and price
- Warning for toxic plants when pets live at home
- Pot sizes that share one stock, wish list, promo code

**Delivery**
- Choose a delivery day: Tuesday to Friday only, 14:00 cutoff, heat pack in winter
- Cancel until packing; address book
- Report a plant that arrived unwell for a replacement or a refund
- Move delivered plants into the garden in one step
- Inbox for late care, deliveries and guarantees that end soon

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_garden.png" alt="Garden" width="200"><br><sub>Garden</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_garden_plant.png" alt="Garden plant" width="200"><br><sub>Garden plant</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_journal_note.png" alt="Journal note" width="200"><br><sub>Journal note</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_doctor.png" alt="Doctor" width="200"><br><sub>Doctor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_holiday.png" alt="Holiday" width="200"><br><sub>Holiday</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_care_log.png" alt="Care log" width="200"><br><sub>Care log</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_spaces.png" alt="Spaces" width="200"><br><sub>Spaces</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_shop.png" alt="Shop" width="200"><br><sub>Shop</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_plant.png" alt="Plant" width="200"><br><sub>Plant</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_supplies.png" alt="Supplies" width="200"><br><sub>Supplies</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_supply.png" alt="Supply" width="200"><br><sub>Supply</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_basket.png" alt="Basket" width="200"><br><sub>Basket</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_delivery_day.png" alt="Delivery day" width="200"><br><sub>Delivery day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_order_placed.png" alt="Order placed" width="200"><br><sub>Order placed</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_order_detail.png" alt="Order detail" width="200"><br><sub>Order detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_guarantee_claim.png" alt="Guarantee claim" width="200"><br><sub>Guarantee claim</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_add_to_garden.png" alt="Add to garden" width="200"><br><sub>Add to garden</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_account.png" alt="Account" width="200"><br><sub>Account</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_wish_list.png" alt="Wish list" width="200"><br><sub>Wish list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_addresses.png" alt="Addresses" width="200"><br><sub>Addresses</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_address_form.png" alt="Address form" width="200"><br><sub>Address form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_garden_dark.png" alt="Garden dark" width="200"><br><sub>Garden dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Promo code: `GROW10`.

## Architecture

```
lib/
  core/            REST client, mock server, account, theme, widgets
  domain/          plant, care_schedule, doctor, space, garden, cart, order, store_policy, notice
  data/            JSON mappers and seed/
  presentation/
    cubits/        basket and garden preferences
    garden_desk.dart  use cases that touch several collections
    pages/  widgets/
```

Rules live in `domain/` as pure Dart. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/plants` | id, name, latin, care, form, price, light, waterDays, feedDays, humidity, petSafe, potColor, description, tip, stock |
| `/supplies` | id, name, kind, size, price, stock, color, description, usage |
| `/spaces` | id, name, light (1-3), humidity (1-3) |
| `/garden` | id, speciesId, nickname, spaceId, potCm, acquiredAt, snoozed {kind: date} |
| `/care_events` | id, plantId, kind (water, feed, mist, repot), at |
| `/journal` | id, plantId, at, heightCm, health (1-5), note |
| `/cart` | id, productId, name, variant, unitPrice, isPlant, potCm, quantity |
| `/orders` | id, placedAt, deliveryDay, lines, subtotal, discount, shipping, recipient, address, cancelledAt, claims, planted |
| `/addresses` | id, label, recipient, street, city, postcode, isDefault |
| `/saved` | id (plant id) |

Each collection uses `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the order, care and garden flows, and the screenshot tour opens every screen on two phone sizes.

## Limitations

- Prices, stock and people are fictional. Payment is not integrated; orders are on invoice.
- Care dates are general guidance from species data, not sensor readings.
- The doctor ranks common causes. It does not analyse photos.
- Claims are accepted automatically and delivery status follows the clock.
- Delivery days do not account for public holidays.
- Reminders appear in the in-app inbox only; there are no push notifications.
