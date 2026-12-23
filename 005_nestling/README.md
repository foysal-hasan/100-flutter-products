# Nestling

A furniture shop with a tape measure: plan the room at real size, check the way in, choose who builds it.

## Features

**Room planner**
- Rooms with real dimensions, a door, a window and a budget
- Drag, turn and recolour furniture on a true-to-scale floor plan; pieces align with walls
- Warnings for overlaps, a blocked door and gaps under 60 cm
- Finds a free spot for every piece you add and says when nothing is left
- Buy the whole plan in one tap; edit or delete rooms with undo

**Choosing**
- 18 pieces drawn to scale in their finishes, with room scenes
- Filter by available width, price and stock; search by name, material or colour
- "The way in": every box is checked against your door, stairs and lift
- Free material samples, five per box, with a record of what you already have

**Delivery**
- Three service levels: to the door, to the room, or built for you, priced by assembly time
- Delivery calendar with full windows, no Sundays, and a start date set by the slowest piece
- Extra crew for heavy orders on high floors without a lift
- Change the date or cancel for free until 48 hours before; 60-day returns

**After delivery**
- Assembly guides that remember where you stopped
- Free replacement parts per item, with arrival dates
- Inbox for deliveries, change deadlines, samples and parts

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_catalog.png" alt="Catalog" width="200"><br><sub>Catalog</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_furniture.png" alt="Furniture" width="200"><br><sub>Furniture</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_my_rooms.png" alt="My rooms" width="200"><br><sub>My rooms</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_room_plan.png" alt="Room plan" width="200"><br><sub>Room plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_room_conflict.png" alt="Room conflict" width="200"><br><sub>Room conflict</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_add_piece.png" alt="Add piece" width="200"><br><sub>Add piece</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_measure_room.png" alt="Measure room" width="200"><br><sub>Measure room</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_way_in.png" alt="Way in" width="200"><br><sub>Way in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_samples.png" alt="Samples" width="200"><br><sub>Samples</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_cart.png" alt="Cart" width="200"><br><sub>Cart</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_delivery.png" alt="Delivery" width="200"><br><sub>Delivery</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_order_placed.png" alt="Order placed" width="200"><br><sub>Order placed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_saved.png" alt="Saved" width="200"><br><sub>Saved</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_orders.png" alt="Orders" width="200"><br><sub>Orders</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_order_detail.png" alt="Order detail" width="200"><br><sub>Order detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_change_date.png" alt="Change date" width="200"><br><sub>Change date</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_assembly.png" alt="Assembly" width="200"><br><sub>Assembly</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_missing_part.png" alt="Missing part" width="200"><br><sub>Missing part</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_addresses.png" alt="Addresses" width="200"><br><sub>Addresses</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_address_form.png" alt="Address form" width="200"><br><sub>Address form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_discover_dark.png" alt="Discover dark" width="200"><br><sub>Discover dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_room_plan_dark.png" alt="Room plan dark" width="200"><br><sub>Room plan dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Promo code: `HOME10`.

## Architecture

```
lib/
  core/            REST client, mock server, account, theme, widgets
  domain/          furniture, floor_plan, home_access, delivery, order, assembly, samples, notice
  data/            JSON mappers and seed/
  presentation/
    cubits/        cart and home preferences
    home_desk.dart  use cases that touch several collections
    pages/  widgets/
```

Collision checks, delivery windows and quotes live in `domain/` as pure Dart. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/furniture` | id, name, room, kind, price, material, finishes {name: hex}, widthCm, depthCm, heightCm, weightKg, leadDays, assemblyMinutes, parcels [[l, w, h]], description, parts, steps |
| `/room_plans` | id, name, widthCm, depthCm, budget, door, window {wall, offsetCm, widthCm}, placements [{id, furnitureId, finish, x, y, quarterTurns}] |
| `/home_access` | id, doorCm, stairsCm, floor, lift |
| `/cart` | id, furnitureId, name, finish, unitPrice, weightKg, assemblyMinutes, leadDays, quantity |
| `/delivery_calendar` | id (yyyy-MM-dd), full [windows] |
| `/orders` | id, placedAt, lines, discount, shipping, service, level, deliveryDay, window, recipient, address, cancelledAt, returned |
| `/sample_boxes` | id, swatches, orderedAt, address |
| `/assembly_progress` | id (order and line), done [step numbers] |
| `/part_requests` | id, itemId, code, name, quantity, requestedAt |
| `/saved` | id (furniture id) |
| `/addresses` | id, label, recipient, street, city, postcode, isDefault |

Each collection uses `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the planning, purchase, rescheduling and assembly flows, and the screenshot tour opens every screen on two phone sizes.

## Limitations

- Furniture, prices and people are fictional. Pieces are illustrations, not photographs or 3D models.
- Rooms are rectangular, with one door and one window. Measurements are entered by hand.
- The access check compares box sizes with doors and stairs; it is a guide, not a promise.
- Payment is not integrated; orders are on invoice. Delivery status follows the clock.
- The delivery calendar is sample data and is not reduced by new orders.
- Messages appear in the in-app inbox only; there are no push notifications.
