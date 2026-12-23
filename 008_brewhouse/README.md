# Brewhouse

Order-ahead coffee with drinks you build yourself, a prepaid card, stamps, passes and an honest caffeine meter.

## Features

**Order**
- 14 drinks and 5 bakery items, drawn in code. The glass changes with size, milk, syrup and extra shots
- Price, caffeine, calories and dairy update as you customise
- Save any drink as a "usual" and add it with one tap
- Menu search with "no caffeine", "dairy free" and "under 200 kcal" filters; items can be sold out per store

**Pickup**
- Five stores with weekday and weekend hours, live queue and a drawn map
- Pickup times that respect the queue, bag size and closing time, or roll over to the next opening day
- Order ticket with progress and counter code, one-minute free cancellation, reorder

**Pay and save**
- Brew card with top-ups, bonus credit, refunds and a full ledger
- Stamp card: eight paid cups buy a free one. Free and pass cups earn nothing, cancelled orders lose their stamps
- Coffee passes covering one drink per day, with savings and a day-by-day view
- Gift credit by code: send, copy, redeem once

**Know your intake**
- Active caffeine curve with a five-hour half-life, estimated bedtime, daily limit and weekly chart

**Account**
- Inbox computed from orders, rewards, gifts, pass expiry and low balance
- Settings for store, milk, size, caffeine limit, payment and theme

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_stamps.png" alt="Onboarding stamps" width="200"><br><sub>Onboarding stamps</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_menu.png" alt="Menu" width="200"><br><sub>Menu</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_drink.png" alt="Drink" width="200"><br><sub>Drink</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_drink_options.png" alt="Drink options" width="200"><br><sub>Drink options</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_save_usual.png" alt="Save usual" width="200"><br><sub>Save usual</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_usuals.png" alt="Usuals" width="200"><br><sub>Usuals</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_bag.png" alt="Bag" width="200"><br><sub>Bag</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_order_ticket.png" alt="Order ticket" width="200"><br><sub>Order ticket</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_wallet.png" alt="Wallet" width="200"><br><sub>Wallet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_top_up.png" alt="Top up" width="200"><br><sub>Top up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_gifts.png" alt="Gifts" width="200"><br><sub>Gifts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_send_gift.png" alt="Send gift" width="200"><br><sub>Send gift</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_coffee_pass.png" alt="Coffee pass" width="200"><br><sub>Coffee pass</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_stamps.png" alt="Stamps" width="200"><br><sub>Stamps</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_stores.png" alt="Stores" width="200"><br><sub>Stores</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_store.png" alt="Store" width="200"><br><sub>Store</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_caffeine.png" alt="Caffeine" width="200"><br><sub>Caffeine</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Try gift code `PLUM-7K2M`.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         drink pricing, bag, quote, stores, orders, loyalty, pass, wallet, gifts, caffeine, inbox
  data/           JSON mappers, repositories and seed data
  presentation/
    cubits/       bag and preferences
    pages/        one file per screen
    widgets/      cards, sheets, painters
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
| `/menu` | id, name, category, note, description, price, color, art, caffeine, kcal, takesMilk, containsDairy, isSeasonal, soldOutAt[] |
| `/stores` | id, name, street, about, distanceKm, weekdayOpens, weekdayCloses, weekendOpens, weekendCloses (minutes after midnight), queue, amenities[], color, mapX, mapY |
| `/orders` | id, code, lines[] (itemId, name, summary, isDrink, config, quantity, total, caffeine), subtotal, rewardDiscount, passDiscount, payment, storeId, storeName, placedAt, pickupAt, prepMinutes, collectedAt, cancelledAt |
| `/wallet` | id, kind, amount (signed), at, detail, orderId |
| `/gifts` | id, code, amount, person, message, createdAt, isIncoming, redeemedAt |
| `/passes` | id, plan (filter, everyday), startsAt |
| `/usuals` | id, name, itemId, config (size, milk, syrup, sugar, extraShots, decaf) |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`test/domain_test.dart` covers pricing, stamps, passes, pickup times, wallet limits, gifts and caffeine. The
screenshot tour opens every screen at 390x844 and 360x640 and fails on overflow.

## Limitations

- No real payments. Top-ups add demo credit, and the balance is computed in the app; a server must own it.
- Order progress follows the clock. No store receives the order.
- The code on the ticket is decorative, staff would read the number. It is not a scannable QR code.
- Gift codes only work within this demo account's data.
- The caffeine curve is an estimate, not medical advice.
