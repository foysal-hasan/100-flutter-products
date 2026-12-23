# Forkful

Food delivery with real ordering rules: opening hours, offers, scheduled slots, live tracking, refunds and rewards.

## Features

**Discover**
- 14 restaurants and 90 dishes with diets, calories, sold-out items and hand-drawn vector artwork
- Sort by rating, speed, distance or fee; filter by cuisine, price, delivery time, diet and open now
- Search across restaurants, dishes and menu sections, with recent and popular searches
- Reorder a past meal in one tap, at today's prices, with a note about anything that is gone

**Restaurant and menu**
- Required choices (bun, size, spice) and optional extras with limits, plus a note for the kitchen
- Menu search, section filters, hours that run past midnight, and next opening time
- Reviews with score distribution and sorting

**Cart and checkout**
- Edit any line, minimum order, free delivery meter, undo after emptying the cart
- Offers by code: percentage with a cap, fixed amount, free delivery, minimum spend, cuisine limits, expiry
- Delivery or pickup, as soon as possible or a half-hour slot within opening hours, rider tip, cash or card

**After ordering**
- Live stages, countdown and route map; free cancellation until the kitchen starts, which also returns the offer
- Itemised receipts, order search, item-level refunds within 7 days, reviews you can edit or delete
- Spending insights by month and cuisine

**Account**
- Points from delivered food, redeemable for vouchers
- Address book, payment methods with Luhn and expiry checks, inbox computed from orders and offers
- Settings for diet, usual tip, doorstep drop-off, cutlery and theme

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_search_results.png" alt="Search results" width="200"><br><sub>Search results</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_restaurant.png" alt="Restaurant" width="200"><br><sub>Restaurant</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_dish_options.png" alt="Dish options" width="200"><br><sub>Dish options</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_restaurant_reviews.png" alt="Restaurant reviews" width="200"><br><sub>Restaurant reviews</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_saved.png" alt="Saved" width="200"><br><sub>Saved</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_cart.png" alt="Cart" width="200"><br><sub>Cart</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_offers.png" alt="Offers" width="200"><br><sub>Offers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_schedule.png" alt="Schedule" width="200"><br><sub>Schedule</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_order_tracking.png" alt="Order tracking" width="200"><br><sub>Order tracking</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_order_receipt.png" alt="Order receipt" width="200"><br><sub>Order receipt</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_report_issue.png" alt="Report issue" width="200"><br><sub>Report issue</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_write_review.png" alt="Write review" width="200"><br><sub>Write review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_account.png" alt="Account" width="200"><br><sub>Account</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_rewards.png" alt="Rewards" width="200"><br><sub>Rewards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_addresses.png" alt="Addresses" width="200"><br><sub>Addresses</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_address_form.png" alt="Address form" width="200"><br><sub>Address form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_payment_methods.png" alt="Payment methods" width="200"><br><sub>Payment methods</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_card_form.png" alt="Card form" width="200"><br><sub>Card form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_my_reviews.png" alt="My reviews" width="200"><br><sub>My reviews</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_discover_dark.png" alt="Discover dark" width="200"><br><sub>Discover dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. New accounts can be created too.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         cart, quote, voucher, checkout, order, slots, rewards, insights, activity
  data/           JSON mappers, repositories and seed data
  presentation/
    cubits/       cart and preferences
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
| `/restaurants` | id, name, cuisine, about, street, rating, ratingCount, minutes, distanceKm, priceTier, deliveryFee, minOrder, opensAt, closesAt, color, favourite, menu[] (id, name, description, price, section, art, kcal, diets[], popular, soldOut, groups[] of options) |
| `/orders` | id, number, restaurantId, restaurantName, cuisine, color, items[] (dishId, name, art, quantity, total, optionIds[], optionNames[], note), subtotal, delivery, service, discount, tip, address, instructions, payment, pickup, voucherId, placedAt, minutes, scheduledFor, cancelledAt, issue, refunded |
| `/reviews` | id, restaurantId, orderId, author, stars, comment, tags[], createdAt |
| `/vouchers` | id, code, title, kind, value, cap, minSpend, cuisine, pointsCost, expiresAt, usedAt |
| `/addresses` | id, kind, label, street, details, instructions, isDefault |
| `/cards` | id, network, last4, holder, expiryMonth, expiryYear, isDefault |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`test/domain_test.dart` covers pricing, vouchers, opening hours, slots, cancellation and refunds. The screenshot
tour opens every screen at 390x844 and 360x640 and fails on overflow.

## Limitations

- No payment is taken. Cards are validated on the device and only the last four digits are kept.
- Order progress is simulated from the clock, twelve times faster than real life. The map is drawn, not live.
- Refunds are approved instantly. A real service would review them.
- Prices and discounts are computed in the app; a production backend must recompute them.
- The cart is kept in memory and is lost when the app closes.
