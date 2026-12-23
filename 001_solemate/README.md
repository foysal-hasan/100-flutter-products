# Solemate

A sneaker shop built around fair drops: one free ticket per person, a held pair for winners, and alerts for the size you missed.

## Features

**Drops**
- Release calendar with live countdowns, reminders and past drops
- Draws: enter once with your size, change it or leave until closing, results an hour later
- Winning pairs are held for 24 hours and expire if not bought
- First-come releases limited to one pair per person

**Finding the right size**
- Foot measurement with length and width, turned into a size for every model
- Recommendations adjust for pairs that run small or large
- Restock alerts on any sold-out size, with the expected delivery date
- Sizes shown as EU, US or UK across the whole app

**Shopping**
- Search by model, brand or colour; filter by size in stock, brand, price and markdowns; four sort orders
- Saved pairs with price-drop messages
- Reviews from owners only, with rating spread, fit consensus, editing and undo after delete

**Orders**
- Cart limited by real stock, promo codes that skip drops, free-delivery progress
- Address book with a default address, standard and express delivery
- Tracking timeline, cancellation until packing, 30-day returns with exact partial refunds, buy again
- Inbox for draw results, restocks, markdowns and deliveries, with topics you can switch off

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_shop.png" alt="Shop" width="200"><br><sub>Shop</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_catalog.png" alt="Catalog" width="200"><br><sub>Catalog</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_sneaker.png" alt="Sneaker" width="200"><br><sub>Sneaker</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_size_alert.png" alt="Size alert" width="200"><br><sub>Size alert</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_reviews.png" alt="Reviews" width="200"><br><sub>Reviews</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_write_review.png" alt="Write review" width="200"><br><sub>Write review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_your_fit.png" alt="Your fit" width="200"><br><sub>Your fit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_drops.png" alt="Drops" width="200"><br><sub>Drops</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_draw.png" alt="Draw" width="200"><br><sub>Draw</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_draw_entries.png" alt="Draw entries" width="200"><br><sub>Draw entries</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_cart.png" alt="Cart" width="200"><br><sub>Cart</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_order_placed.png" alt="Order placed" width="200"><br><sub>Order placed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_order_detail.png" alt="Order detail" width="200"><br><sub>Order detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_return_items.png" alt="Return items" width="200"><br><sub>Return items</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_you.png" alt="You" width="200"><br><sub>You</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_saved_pairs.png" alt="Saved pairs" width="200"><br><sub>Saved pairs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_size_alerts.png" alt="Size alerts" width="200"><br><sub>Size alerts</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_address_form.png" alt="Address form" width="200"><br><sub>Address form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_shop_dark.png" alt="Shop dark" width="200"><br><sub>Shop dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Promo codes: `SOLE15`, `FIRSTPAIR`.

## Architecture

```
lib/
  core/            REST client, mock server, account, theme, widgets
  domain/          sneaker, drop, size_alert, fit_profile, cart_summary, order, review, notice
  data/            JSON mappers and seed/
  presentation/
    cubits/        cart and store preferences
    order_desk.dart  keeps orders, stock, cart and draw entries consistent
    pages/  widgets/
```

Rules live in `domain/` as pure Dart. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/sneakers` | id, name, brand, category, colorway, price, previousPrice, reducedAt, color, accent, stock {size: pairs}, restocks [{size, at, quantity}], description, fit, weightGrams, dropMm, materials, dropOnly |
| `/drops` | id, sneakerId, kind (draw, release), opensAt, closesAt, pairs, winRate, story |
| `/drop_entries` | id (drop id), size, enteredAt, ticket, purchased |
| `/drop_reminders` | id (drop id) |
| `/size_alerts` | id, sneakerId, size, createdAt |
| `/reviews` | id, sneakerId, authorId, author, rating, body, fit, size, createdAt |
| `/saved` | id (sneaker id), priceWhenSaved |
| `/fit_profiles` | id, footLengthCm, width |
| `/cart` | id, productId, name, size, unitPrice, quantity, dropId, reservedUntil |
| `/orders` | id, placedAt, lines, subtotal, discount, shipping, recipient, address, method, cancelledAt, returned |
| `/addresses` | id, label, recipient, street, city, postcode, isDefault |

Each collection uses `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the purchase, draw, alert and settings flows, and the screenshot tour opens every screen on two phone sizes.

## Limitations

- Brands, products, reviews and people are fictional.
- Payment is not integrated; orders are pay on delivery.
- Draw tickets are generated on the device. A real shop must draw on its server.
- Order status advances with elapsed time. Stock changes are made by the client, so a real backend should do this in the order request.
- Messages appear in the in-app inbox only; there are no push notifications.
