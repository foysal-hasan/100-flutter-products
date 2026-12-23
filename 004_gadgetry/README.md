# Gadgetry

An electronics store that helps you choose, protects the price you paid and stays around for repairs.

## Features

**Choose**
- Match score per device, weighted for what you care about: speed, battery, picture and sound, weight or price
- Compare up to three devices of a category; the best value in every row is marked, equal rows can be hidden
- Search, category rail, price limit and four sort orders
- Configurations with their own price, accessories checked against the devices you own

**Pay the right price**
- 90-day price history and alerts at the price you name
- Price match: if it drops within 30 days of buying, claim the difference once per item
- Trade-in quotes from model, condition and two checks, valid 14 days and taken off at checkout
- Interest-free payments over 6 or 12 months that add up to the cent, with a payment tracker

**Own**
- Purchased devices appear automatically with serial number and warranty; register others by hand
- Optional Shield plan: three years, accidents included
- Report a fault and see the cost first: free, fixed fee or quote, depending on cover
- Repair tracking, withdrawal until diagnosis, 30-day returns

**Account**
- Orders with delivery steps, cancellation that frees the trade-in, address book
- Inbox for prices, orders, repairs, ending cover and expiring offers, each topic can be muted

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_store.png" alt="Store" width="200"><br><sub>Store</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_refine.png" alt="Refine" width="200"><br><sub>Refine</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_gadget.png" alt="Gadget" width="200"><br><sub>Gadget</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_price_history.png" alt="Price history" width="200"><br><sub>Price history</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_price_alert.png" alt="Price alert" width="200"><br><sub>Price alert</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_compare.png" alt="Compare" width="200"><br><sub>Compare</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_devices.png" alt="Devices" width="200"><br><sub>Devices</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_device.png" alt="Device" width="200"><br><sub>Device</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_register_device.png" alt="Register device" width="200"><br><sub>Register device</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_report_fault.png" alt="Report fault" width="200"><br><sub>Report fault</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_repair.png" alt="Repair" width="200"><br><sub>Repair</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_trade_in.png" alt="Trade in" width="200"><br><sub>Trade in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_trade_in_offer.png" alt="Trade in offer" width="200"><br><sub>Trade in offer</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_cart.png" alt="Cart" width="200"><br><sub>Cart</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_checkout.png" alt="Checkout" width="200"><br><sub>Checkout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_order_placed.png" alt="Order placed" width="200"><br><sub>Order placed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_order_detail.png" alt="Order detail" width="200"><br><sub>Order detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_price_alerts.png" alt="Price alerts" width="200"><br><sub>Price alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_account.png" alt="Account" width="200"><br><sub>Account</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_addresses.png" alt="Addresses" width="200"><br><sub>Addresses</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_address_form.png" alt="Address form" width="200"><br><sub>Address form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_store_dark.png" alt="Store dark" width="200"><br><sub>Store dark</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_devices_dark.png" alt="Devices dark" width="200"><br><sub>Devices dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Promo code: `BYTE5`.

## Architecture

```
lib/
  core/            REST client, mock server, account, theme, widgets
  domain/          gadget, matching, cart, order, trade_in, device, claim, notice
  data/            JSON mappers and seed/
  presentation/
    cubits/        cart and store preferences
    service_desk.dart  use cases that touch several collections
    pages/  widgets/
```

Rules live in `domain/` as pure Dart. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/gadgets` | id, name, category, kind, color, stock, summary, prices [{since, price}], specs [{label, value, amount, trait, lowerIsBetter}], configurations [{label, surcharge}], worksWith, inTheBox |
| `/price_alerts` | id (gadget id), target, createdAt |
| `/trade_models` | id, name, kind, topValue |
| `/trade_ins` | id, modelId, name, kind, condition, value, createdAt, orderId |
| `/cart` | id, gadgetId, name, variant, unitPrice, quantity, shield |
| `/orders` | id, placedAt, lines, discount, shipping, credit, recipient, address, months, tradeInId, cancelledAt, returned, priceMatches |
| `/devices` | id, name, kind, serial, purchasedAt, price (hand-registered only) |
| `/claims` | id, deviceId, deviceName, issue, description, handover, cost, filedAt, withdrawnAt |
| `/addresses` | id, label, recipient, street, city, postcode, isDefault |

Each collection uses `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the purchase, comparison, price match and repair flows, and the screenshot tour opens every screen on two phone sizes.

## Limitations

- Brands, devices, benchmark numbers and prices are fictional.
- Payment is not integrated. Instalments are a schedule, not a credit agreement.
- Trade-in quotes, price matches and repairs are accepted automatically; order and repair status follow the clock.
- Serial numbers of purchased devices are generated in the app.
- Alerts appear in the in-app inbox only; there are no push notifications.
