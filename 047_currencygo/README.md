# CurrencyGo

Travel money companion: convert with a calculator, see what each card really costs, and keep a trip on budget.

## Features

**Convert**
- One price shown in every starred currency, with a calculator keypad that respects precedence
- Optional card fees in every result; last amount and base are remembered
- Save quotes with a note and see how they moved with the rate

**Pay smarter**
- Ranks cards, ATMs and exchange desks by total cost for a given price
- Your own cards with transaction fee, rate markup and flat fee

**Rates**
- 20 currencies with search, sorting by movement and 90 days of history
- High, low, average and where today sits in the range
- Alerts above or below a target, with validation, pause and a tab badge
- Cheat sheet: price table, head-maths shortcut with its error, tipping custom

**Trips**
- Budget in the home currency, safe-to-spend today, category and day charts, cost per person
- Spends in any currency with the value locked in, search, filters and CSV export
- Cash on hand per currency with the real rate after fees; cash spends cannot exceed it

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_fees.png" alt="Onboarding fees" width="200"><br><sub>Onboarding fees</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_convert.png" alt="Convert" width="200"><br><sub>Convert</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_calculator_with_fees.png" alt="Calculator with fees" width="200"><br><sub>Calculator with fees</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_currency_picker.png" alt="Currency picker" width="200"><br><sub>Currency picker</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_best_way_to_pay.png" alt="Best way to pay" width="200"><br><sub>Best way to pay</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_edit_card.png" alt="Edit card" width="200"><br><sub>Edit card</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_save_conversion.png" alt="Save conversion" width="200"><br><sub>Save conversion</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_saved_conversions.png" alt="Saved conversions" width="200"><br><sub>Saved conversions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_rates.png" alt="Rates" width="200"><br><sub>Rates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_rate_detail.png" alt="Rate detail" width="200"><br><sub>Rate detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_cheat_sheet.png" alt="Cheat sheet" width="200"><br><sub>Cheat sheet</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_trips.png" alt="Trips" width="200"><br><sub>Trips</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_trip_detail.png" alt="Trip detail" width="200"><br><sub>Trip detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_new_trip.png" alt="New trip" width="200"><br><sub>New trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_add_spend.png" alt="Add spend" width="200"><br><sub>Add spend</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_all_spends.png" alt="All spends" width="200"><br><sub>All spends</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_cash_on_hand.png" alt="Cash on hand" width="200"><br><sub>Cash on hand</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_new_alert.png" alt="New alert" width="200"><br><sub>New alert</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_convert_dark.png" alt="Convert dark" width="200"><br><sub>Convert dark</sub></td></tr>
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
  core/           REST client, mock server, theme, shared widgets
  domain/         currency maths, calculator, payments, alerts, trip reports
  data/           JSON mappers, repositories, seed data
  presentation/   cubits, pages, widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/currencies` | id (ISO code), name, symbol, region, decimals, tipping, history, favourite |
| `/payment_options` | id, name, kind, feePercent, markupPercent, fixedUsd |
| `/conversions` | id, from, to, amount, result, date, note |
| `/alerts` | id, from, to, above, target, created, paused |
| `/trips` | id, name, code, start, end, budgetUsd, travellers |
| `/spends` | id, tripId, title, amount, code, usd, category, date, paidWith, note |
| `/cash_top_ups` | id, tripId, code, amount, usd, source, date |

`history` holds daily units per US dollar, oldest first.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover conversion, the calculator, payment ranking, alerts, budgets, cash and CSV export.
Flow tests use the keypad, log cash spends and create an alert.

## Limitations

- Rates and their history are generated sample data, not live quotes.
- Alerts are checked while the app is open; there are no push notifications.
- Tipping notes are general guidance.
- Trip totals convert at today's rate when you change the home currency.
