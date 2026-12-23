# SubTrack

Every subscription in one place, with a warning before the money is gone.

## Features

**Track**
- Weekly to yearly billing that respects month ends, with a catalogue of ready-made services
- Free trials with a countdown to the first charge
- Price changes from a given day; "paid so far" uses the price valid at each charge
- Pauses that end by themselves, cancellation, subscribing again, all with undo
- Search, status and category filters, four sort orders, CSV export

**See it coming**
- Month calendar with every charge and the difference to the month before
- Money leaving in the last and next twelve months, charge by charge
- Alerts for ending trials, notice periods, renewals, price rises, expiring cards and your limit

**Spend less**
- Check up: rate how much you use each service, one question at a time
- Lists what you hardly use and where the yearly plan is cheaper
- Switch to the yearly plan at the next renewal; the old plan keeps its history
- Cancellation page: how long you can use it, whether you pay once more, what you save
- Total not spent since you cancelled

**Share**
- Split a subscription in equal parts; cents always add up to the full price
- What each person owes this month, with received payments
- Cards with everything charged to them and what fails when they expire

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_alerts.png" alt="Onboarding alerts" width="200"><br><sub>Onboarding alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_overview.png" alt="Overview" width="200"><br><sub>Overview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_subscriptions.png" alt="Subscriptions" width="200"><br><sub>Subscriptions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_subscription_detail.png" alt="Subscription detail" width="200"><br><sub>Subscription detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_pause.png" alt="Pause" width="200"><br><sub>Pause</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_price_change.png" alt="Price change" width="200"><br><sub>Price change</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_cancel.png" alt="Cancel" width="200"><br><sub>Cancel</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_choose_service.png" alt="Choose service" width="200"><br><sub>Choose service</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_new_subscription.png" alt="New subscription" width="200"><br><sub>New subscription</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_check_up.png" alt="Check up" width="200"><br><sub>Check up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_sharing.png" alt="Sharing" width="200"><br><sub>Sharing</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_person.png" alt="Person" width="200"><br><sub>Person</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_cards.png" alt="Cards" width="200"><br><sub>Cards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_overview_light.png" alt="Overview light" width="200"><br><sub>Overview light</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you), or create your own.

## Architecture

```
lib/
  core/            REST client, mock server, session, theme, shared widgets
  domain/          subscription (schedule, status, notice), spending, wallet, alerts
  data/            REST repositories and JSON mapping, demo seed, service catalogue
  presentation/    preferences cubit, pages, widgets
```

Charges are never stored. `Subscription.chargesBetween` derives them from the billing cycle, pauses,
cancellation and price history, so the calendar, totals and forecasts always agree. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/subscriptions` | `id, name, category, price, cycle, firstBilled, status, priceChanges[{from, price}], history[{on, status, until?}], hasTrial, noticeDays, yearlyPrice?, cardId?, sharedWith[], note, replacedBy?` |
| `/cards` | `id, label, lastDigits, expires, color` |
| `/people` | `id, name` |
| `/settlements` | `id, personId, amount, date` |
| `/checks` | `id, subscriptionId, usage, date` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover renewal dates, pauses, notice periods, trials, price history, cost sharing, alerts
and reviews. Flow tests pause and undo, add from the catalogue and settle a debt.

## Limitations

- SubTrack records what you tell it. It does not read bank data or cancel with providers.
- Alerts appear in the app; no push notifications are sent.
- The service catalogue is fictional sample data with fixed prices.
- Open shares are counted per calendar month; older unpaid months are not carried over.
- The default backend is a mock server on the device.
