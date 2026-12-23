# PackLight

Packing lists that weigh your bags, check them against airline rules and learn what you never use.

## Features

**Lists that write themselves**
- Trip type, dates, temperature, rain, activities and laundry rhythm decide what goes on the list and how many
- Weights come from your own gear closet when you have weighed the thing
- Clothes and gadgets that stayed unused on two trips are left out; documents and medicine never are
- Templates to reuse, edit or create from any trip

**Bags you can see through**
- X-ray view of every bag: layers by category, stacked to scale, with the allowance as a dashed line
- Personal item, carry-on and checked bags with empty weight, custom or airline allowance and a real scale reading
- Move items between bags, wear heavy ones, or let the app spread the weight

**Airport check**
- Overweight bags, liquids over 100 ml, more than one litre in total, batteries in the hold and blades in the cabin
- One-tap fixes with undo wherever the repair is clear

**Packing**
- Packing mode shows one thing at a time, bag by bag, with skip and leave-at-home
- Last-minute items, tasks before departure and repacking for the way home
- Reminders for due tasks, open items, airport problems and trip reviews

**Insights**
- Review what you used after a trip
- Share of things used, weight carried for nothing, load per trip, weight by category and estimate accuracy

Works in kilograms or pounds.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_lists.png" alt="Onboarding lists" width="200"><br><sub>Onboarding lists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_new_trip.png" alt="New trip" width="200"><br><sub>New trip</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_trip.png" alt="Trip" width="200"><br><sub>Trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_trip_list.png" alt="Trip list" width="200"><br><sub>Trip list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_bags.png" alt="Bags" width="200"><br><sub>Bags</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_bag_too_heavy.png" alt="Bag too heavy" width="200"><br><sub>Bag too heavy</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_airline_limits.png" alt="Airline limits" width="200"><br><sub>Airline limits</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_airport_check.png" alt="Airport check" width="200"><br><sub>Airport check</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_before_you_go.png" alt="Before you go" width="200"><br><sub>Before you go</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_packing_mode.png" alt="Packing mode" width="200"><br><sub>Packing mode</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_add_item.png" alt="Add item" width="200"><br><sub>Add item</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_trip_review.png" alt="Trip review" width="200"><br><sub>Trip review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_closet.png" alt="Closet" width="200"><br><sub>Closet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_gear.png" alt="Gear" width="200"><br><sub>Gear</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_templates.png" alt="Templates" width="200"><br><sub>Templates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_template.png" alt="Template" width="200"><br><sub>Template</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_reminders.png" alt="Reminders" width="200"><br><sub>Reminders</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_trips_dark.png" alt="Trips dark" width="200"><br><sub>Trips dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account is needed. Sample trips, gear and templates are included.

## Architecture

```
lib/
  app.dart          composition root: brand, onboarding, providers, tabs
  core/             REST client, mock server, theme, shared widgets
  domain/           item, luggage, trip, gear, generator, checks, insights, reminders, weight
  data/             JSON mappers and seed records
  presentation/
    pack_context.dart     actions with undo, category and unit helpers
    cubits/ pages/ widgets/
```

Dependencies point inward: presentation to domain, data to domain. Rules live in `domain/` and are unit tested.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

Each collection needs `GET /c`, `POST /c`, `PUT /c/:id` and `DELETE /c/:id`. Weights are in grams.

| Collection | Fields |
|---|---|
| `trips` | id, name, type, departs, nights, low, high, isReviewed, isReturning, luggage[], items[], tasks[] |
| `trips.luggage[]` | id, name, kind, limitGrams, tareGrams, measuredGrams |
| `trips.items[]` | id, name, category, grams, quantity, isPacked, luggageId, isWorn, isLastMinute, millilitres, restriction, gearId, wasUsed |
| `trips.tasks[]` | id, title, daysBefore, isDone |
| `gear` | id, name, category, grams, millilitres, restriction, note |
| `templates` | id, name, type, summary, items[] |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`rules_test.dart` covers weights, airport rules, the generator and reminders. `app_test.dart` creates a trip and packs it.
`screenshots_test.dart` opens every screen on two phone sizes and fails on overflow.

## Limitations

- The backend is simulated on the device. Lists do not sync between devices.
- Temperatures are entered by hand; no weather service is connected.
- Airline allowances are sample values for fictional airlines. The liquid and battery rules are the common ones and vary by country.
- Reminders appear inside the app. There are no push notifications.
