# Unitly

A unit converter you can talk to: type "5 ft 11 in to cm", turn cups into grams, and add up mixed measurements.

## Features

**Convert**
- Typed conversions with compounds, fractions and symbols: `1 1/2 cup to mL`, `5'11" to cm`, `8 L/100km to mpg`
- 15 categories and more than 80 units, including fuel use, power, force and angles
- Edit either side, swap, copy, star, and see the value in every unit plus feet-and-inches style forms
- Conversion tables with any start and step, copied as CSV
- A page for each unit, and your own units ("box = 14 pieces") that work everywhere, even in typed text

**Kitchen**
- Cups to grams for 20 ingredients, in both directions, with real densities
- Oven settings for conventional, fan, Fahrenheit and gas
- Recipes you create and edit, scaled to any servings, shown as written, in metric or in US cups

**Projects**
- Lists of measurements in mixed units with quantities, totalled in the unit you choose, exported as CSV

**Sizes**
- Shoes, clothes, suits and rings across EU, UK and US, with your own size saved

**Saved**
- History with notes and category filter, favourites, undo after every deletion

**Settings**: precision, separators, metric or US units first, automatic history, theme.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_kitchen.png" alt="Onboarding kitchen" width="200"><br><sub>Onboarding kitchen</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_convert.png" alt="Convert" width="200"><br><sub>Convert</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_typed_conversion.png" alt="Typed conversion" width="200"><br><sub>Typed conversion</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_converter.png" alt="Converter" width="200"><br><sub>Converter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_table.png" alt="Table" width="200"><br><sub>Table</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_unit.png" alt="Unit" width="200"><br><sub>Unit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_sizes.png" alt="Sizes" width="200"><br><sub>Sizes</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_own_units.png" alt="Own units" width="200"><br><sub>Own units</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_new_unit.png" alt="New unit" width="200"><br><sub>New unit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_kitchen.png" alt="Kitchen" width="200"><br><sub>Kitchen</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_recipe.png" alt="Recipe" width="200"><br><sub>Recipe</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_edit_recipe.png" alt="Edit recipe" width="200"><br><sub>Edit recipe</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_projects.png" alt="Projects" width="200"><br><sub>Projects</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_project.png" alt="Project" width="200"><br><sub>Project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_measurement.png" alt="Measurement" width="200"><br><sub>Measurement</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_favourites.png" alt="Favourites" width="200"><br><sub>Favourites</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_convert_dark.png" alt="Convert dark" width="200"><br><sub>Convert dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account is needed.

## Architecture

```
lib/
  app.dart          composition root: brand, providers, tabs
  domain/           units, catalog, query parser, mixed forms, kitchen, sizes, records
  data/             JSON mappers and the mock seed
  presentation/
    cubits/         display and behaviour preferences
    pages/          one file per screen
    widgets/        unit field, query result, forms, artwork
  core/             REST client, mock server, design system
```

Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/favourites` | id, category, from, to |
| `/conversions` | id, category, from, to, value, createdAt, note |
| `/units` | id, category, name, symbol, amount, of |
| `/projects` | id, name, category, target, updatedAt, items[id, name, value, unit, quantity] |
| `/recipes` | id, name, servings, ovenCelsius, lines[name, amount, unit, ingredient] |

Unit factors ship with the app and need no server.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Currencies are left out on purpose: they need live rates.
- Ingredient weights are averages for level cups; packing changes them.
- Size charts are general guides and brands differ.
- Typed conversions understand English unit names only.
