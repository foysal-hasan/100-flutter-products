# Calcify

A calculator that remembers: named values, sheets that add up as you write, graphs and your own formulas.

## Features

**Calculator**
- Live result while typing, correct precedence, percentages, brackets and a scientific keypad
- Named variables (`rent×12`) and the last answer (`ans`), one tap above the keypad
- Clear messages for divided-by-zero, missing brackets and unknown names

**Sheets**
- One sum per line with labels, names, sections, `total` and `prev`, results aligned beside the text
- Saves by itself, copies as text with results, shares variables with the calculator

**Graph**
- Up to five functions with pan, pinch zoom, tap to trace, zeros and crossings

**Formulas**
- 15 ready formulas in five groups, plus your own: letters in the expression become named inputs

**Tools**
- Tip and split with exact cents, loan with extra payments and yearly table, savings, sale price
- Quadratic solver with steps, statistics, number bases with bit operations, dates

**History**
- Search by number or note, pin, annotate, reuse, swipe to delete with undo

**Settings**: six colours, decimals, separators, degrees or radians, currency, history length, haptics, theme.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_graph.png" alt="Onboarding graph" width="200"><br><sub>Onboarding graph</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_calculator.png" alt="Calculator" width="200"><br><sub>Calculator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_scientific.png" alt="Scientific" width="200"><br><sub>Scientific</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_variables.png" alt="Variables" width="200"><br><sub>Variables</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_sheets.png" alt="Sheets" width="200"><br><sub>Sheets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_sheet.png" alt="Sheet" width="200"><br><sub>Sheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_tools.png" alt="Tools" width="200"><br><sub>Tools</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_graph.png" alt="Graph" width="200"><br><sub>Graph</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_formulas.png" alt="Formulas" width="200"><br><sub>Formulas</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_formula.png" alt="Formula" width="200"><br><sub>Formula</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_new_formula.png" alt="New formula" width="200"><br><sub>New formula</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_tip_split.png" alt="Tip split" width="200"><br><sub>Tip split</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_loan.png" alt="Loan" width="200"><br><sub>Loan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_savings.png" alt="Savings" width="200"><br><sub>Savings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_sale_price.png" alt="Sale price" width="200"><br><sub>Sale price</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_quadratic.png" alt="Quadratic" width="200"><br><sub>Quadratic</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_statistics.png" alt="Statistics" width="200"><br><sub>Statistics</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_number_bases.png" alt="Number bases" width="200"><br><sub>Number bases</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_dates.png" alt="Dates" width="200"><br><sub>Dates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_history_entry.png" alt="History entry" width="200"><br><sub>History entry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_tools_light.png" alt="Tools light" width="200"><br><sub>Tools light</sub></td></tr>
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
  domain/           expression parser, sheets, formulas, graph, finance, maths tools
  data/             JSON mappers and seeds
  presentation/
    cubits/         calculator, settings, colour palette
    pages/          one file per screen
    widgets/        keypad, sheet editor, graph view
  core/             REST client, mock server, design system
```

Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/calculations` | id, expression, result, createdAt, note, isPinned |
| `/variables` | id, name, value, note |
| `/sheets` | id, title, text, updatedAt |
| `/formulas` | id, name, category, expression, inputs[name, label, unit], unit, isFavourite |
| `/plots` | id, expression, color, isVisible |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Numbers are 64-bit floating point: about 15 significant digits. The number-bases tool uses exact integers.
- Graph zeros are found numerically, so a curve that only touches the axis may be missed.
- Money tools give estimates and ignore fees.
