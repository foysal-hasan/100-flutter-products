# Coinwise

A personal finance app that shows where money goes, warns before a budget runs out and keeps bills on schedule.

## Features

**Track**
- Income and expenses with merchant suggestions, notes and receipt numbers
- Accounts for checking, savings, cash and credit cards, with live balances and limit usage
- Transfers between accounts that never count as spending
- Duplicate, edit, delete with undo

**Plan**
- Budgets per category with a warning threshold, optional carry-over and a pace marker for today
- Recurring bills and pay days: weekly, every two weeks, monthly or yearly, automatic or confirmed by hand, skippable and pausable
- "Safe to spend": cash minus card debt and the bills still due this month

**Understand**
- Spending ring, category and merchant history, daily spending calendar
- Comparison with the same days of last month, biggest movers, weekday pattern
- Net worth over six months

**Stay on top**
- Alerts for budgets, due and overdue bills, low balances and unusually large purchases
- Search across merchant, category, note and receipt, with filters for category, account, amount and all months
- CSV export by period and account

**Make it yours**
- Custom categories with icon and colour; categories and accounts with history are archived, not deleted
- Five currencies, a month that starts on pay day, reminder lead time, light and dark mode

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_budgets.png" alt="Onboarding budgets" width="200"><br><sub>Onboarding budgets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_overview.png" alt="Overview" width="200"><br><sub>Overview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_due.png" alt="Due" width="200"><br><sub>Due</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_new_entry.png" alt="New entry" width="200"><br><sub>New entry</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_entry_detail.png" alt="Entry detail" width="200"><br><sub>Entry detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_merchant.png" alt="Merchant" width="200"><br><sub>Merchant</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_budgets.png" alt="Budgets" width="200"><br><sub>Budgets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_category.png" alt="Category" width="200"><br><sub>Category</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_budget_form.png" alt="Budget form" width="200"><br><sub>Budget form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_recurring.png" alt="Recurring" width="200"><br><sub>Recurring</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_recurring_form.png" alt="Recurring form" width="200"><br><sub>Recurring form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_accounts.png" alt="Accounts" width="200"><br><sub>Accounts</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_account.png" alt="Account" width="200"><br><sub>Account</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_transfer.png" alt="Transfer" width="200"><br><sub>Transfer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_account_form.png" alt="Account form" width="200"><br><sub>Account form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_categories.png" alt="Categories" width="200"><br><sub>Categories</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_category_form.png" alt="Category form" width="200"><br><sub>Category form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_export.png" alt="Export" width="200"><br><sub>Export</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_overview_dark.png" alt="Overview dark" width="200"><br><sub>Overview dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Sign in with the demo account `alex@example.com` / `demo1234`, or create your own.

## Architecture

```
lib/
  core/           REST client, mock server, session, theme, widgets, charts
  domain/         entities and rules: Books, Ledger, Period, BudgetStatus,
                  RecurringRule, alerts, insights, filter, CSV
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets, onboarding artwork
```

Pages read one `Books` snapshot built from all collections, so every figure in the app comes from the same tested rules. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/entries` | `id, title, amount, categoryId, walletId, date, isIncome, note, receipt, ruleId` |
| `/categories` | `id, name, icon, color, isIncome, isArchived` |
| `/wallets` | `id, name, type, openingBalance, creditLimit, isArchived` |
| `/transfers` | `id, fromId, toId, amount, date, note` |
| `/budgets` | `id, categoryId, limit, alertAt, rollover` |
| `/recurring` | `id, title, amount, categoryId, walletId, frequency, anchor, nextDue, isIncome, autoPost, isPaused` |

Dates are ISO 8601. Amounts are positive; `isIncome` decides the direction.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- The backend is a mock that runs inside the app; no bank is connected and nothing is synced.
- Changing the currency changes the symbol only. Amounts are not converted.
- Alerts appear inside the app; there are no push notifications.
- Automatic recurring entries are recorded the next time the app opens.
- Receipts are stored as numbers and notes, not as photos.
