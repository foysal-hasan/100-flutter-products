# PantryPal

A kitchen inventory that knows what to eat first, writes the shopping list and shows what waste really costs.

## Features

**Stock**
- 29 seeded products drawn on real-looking shelves, or as a plain list; search, filter and sort
- Several batches per product with their own dates. Using food always takes the oldest first
- Opening a package shortens its life (milk: 4 days), but never beyond the printed date
- Add from a catalogue of 34 products with sensible defaults, or create your own
- Custom storage places, moving between them, and a quick count to correct a whole shelf at once

**Shopping**
- Low products join the list by themselves, up to their target amount; skip them for one shop
- Free-form items, estimated cost and the effect on your monthly budget
- "Put away" checks amounts and dates, then stocks the shelves in one go

**Less waste**
- "Use these first" on the home screen, ordered by real expiry
- Ten flexible recipes ranked by how much expiring food they save. Cooking one updates the stock
- Throwing food away asks why. Insights show the share eaten, cost by aisle, main reason and days without waste

**Household**
- Every change is logged with who, when and value, with filters by person and kind
- Undo for using, opening, throwing away, cooking and counting
- Inbox for expiry, low stock and budget; settings for warning days, budget, currency and theme

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_expiry.png" alt="Onboarding expiry" width="200"><br><sub>Onboarding expiry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_shelves.png" alt="Shelves" width="200"><br><sub>Shelves</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_shelves_list.png" alt="Shelves list" width="200"><br><sub>Shelves list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_product.png" alt="Product" width="200"><br><sub>Product</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_product_batches.png" alt="Product batches" width="200"><br><sub>Product batches</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_throw_away.png" alt="Throw away" width="200"><br><sub>Throw away</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_add_food.png" alt="Add food" width="200"><br><sub>Add food</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_product_form.png" alt="Product form" width="200"><br><sub>Product form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_shopping.png" alt="Shopping" width="200"><br><sub>Shopping</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_add_to_list.png" alt="Add to list" width="200"><br><sub>Add to list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_put_away.png" alt="Put away" width="200"><br><sub>Put away</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_household.png" alt="Household" width="200"><br><sub>Household</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_ideas.png" alt="Ideas" width="200"><br><sub>Ideas</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_idea.png" alt="Idea" width="200"><br><sub>Idea</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_quick_count.png" alt="Quick count" width="200"><br><sub>Quick count</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_storage_places.png" alt="Storage places" width="200"><br><sub>Storage places</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_shelves_dark.png" alt="Shelves dark" width="200"><br><sub>Shelves dark</sub></td></tr>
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
  domain/         batches and expiry, shopping list, insights, budget, stocktake, ideas, catalogue, inbox
  data/           JSON mappers, repositories and seed data
  presentation/
    cubits/       preferences
    pages/        one file per screen
    widgets/      shelves, sheets, charts, painted products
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
| `/items` | id, name, group, art, spotId, unit, minimum, target, shelfDays, openDays, price, note, batches[] (id, quantity, expiresOn, addedOn, openedOn) |
| `/spots` | id, name, kind (fridge, freezer, cupboard, counter) |
| `/events` | id, kind (bought, used, wasted, opened, corrected), itemId, itemName, group, quantity, unit, value, at, by, reason |
| `/shopping` | id, name, quantity, unit, group, price, itemId, inCart, skipped |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`test/domain_test.dart` covers batch order, opened packages, list suggestions, stocktake, waste rate and budget. The
screenshot tour opens every screen at 390x844 and 360x640 and fails on overflow.

## Limitations

- Household members are part of the sample history. Inviting people and syncing between phones needs a backend.
- Reminders appear in the app only. There are no push notifications.
- Products are added by name. There is no barcode scanner.
- Quantities are whole units; half a packet counts as one.
- Suggested shelf lives are typical values. Trust the package and your nose.
