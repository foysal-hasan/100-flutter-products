# BudgetBee

Envelope budgeting that tells you what is safe to spend before you spend it.

## Features

**Budget**
- Zero-based pool: every bit of income waits in "Ready to assign" until it has an envelope
- Month-by-month assignments with three automatic fill strategies: monthly plan, last month's
  spending, three-month average. Essentials are funded first and the pool is never overdrawn
- Rollover per envelope: unspent money stays or returns to the pool, overspending is deducted from
  the next month
- Savings envelopes with a goal
- Move money between envelopes with a live before/after preview, and reverse any move later
- Custom icons, colours, groups and order; envelopes with history are archived, never lost

**Spending**
- Log, edit, duplicate and delete expenses, with undo
- Split one purchase over several envelopes; the parts must match the total to the cent
- Warning while typing when a purchase would overspend an envelope
- Search, filter by period, envelope or pending state, and three sort orders
- Payee pages with totals, average visit and history
- CSV export of the filtered list to the clipboard

**Bills**
- Weekly to yearly schedules that respect month ends (31 January, 28 February, 31 March)
- Four-week due calendar, overdue list, pause, skip once
- Paying a bill records the expense and moves the due date in one tap, with undo
- Shortfall check: compares each envelope with everything still due this month

**Insights and alerts**
- Spending by group, monthly trend, plan against actual, month-end projection
- Month review with savings rate, envelopes that went over and envelopes that stayed under
- Alert inbox computed from live data; clear an alert and it returns only if the situation changes

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_assign.png" alt="Onboarding assign" width="200"><br><sub>Onboarding assign</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_budget.png" alt="Budget" width="200"><br><sub>Budget</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_assign_money.png" alt="Assign money" width="200"><br><sub>Assign money</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_envelope_detail.png" alt="Envelope detail" width="200"><br><sub>Envelope detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_overspent_envelope.png" alt="Overspent envelope" width="200"><br><sub>Overspent envelope</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_move_money.png" alt="Move money" width="200"><br><sub>Move money</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_new_envelope.png" alt="New envelope" width="200"><br><sub>New envelope</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_manage_envelopes.png" alt="Manage envelopes" width="200"><br><sub>Manage envelopes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_spending.png" alt="Spending" width="200"><br><sub>Spending</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_spending_filter.png" alt="Spending filter" width="200"><br><sub>Spending filter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_expense_detail.png" alt="Expense detail" width="200"><br><sub>Expense detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_split_expense.png" alt="Split expense" width="200"><br><sub>Split expense</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_bills.png" alt="Bills" width="200"><br><sub>Bills</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_bill_detail.png" alt="Bill detail" width="200"><br><sub>Bill detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_new_bill.png" alt="New bill" width="200"><br><sub>New bill</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_month_review.png" alt="Month review" width="200"><br><sub>Month review</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_payees.png" alt="Payees" width="200"><br><sub>Payees</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_payee_detail.png" alt="Payee detail" width="200"><br><sub>Payee detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_income.png" alt="Income" width="200"><br><sub>Income</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_budget_dark.png" alt="Budget dark" width="200"><br><sub>Budget dark</sub></td></tr>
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
  domain/          envelope, spend, bill, budget (month ledger), alerts, insights, money
  data/            REST repositories and JSON mapping, demo seed
  presentation/    cubits, pages, widgets
```

`BudgetBook` derives every balance from recorded events (income, assignments, moves, expenses), so a
total can never disagree with its history. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/envelopes` | `id, name, icon, color, limit, group, rollover, archived, goal?, position` |
| `/assignments` | `id (envelopeId-year-month), envelopeId, month, amount` |
| `/moves` | `id, fromId, toId, amount, date` |
| `/incomes` | `id, source, amount, date` |
| `/spends` | `id, payee, date, splits[{envelopeId, amount}], memo, cleared, billId?` |
| `/bills` | `id, name, envelopeId, amount, cadence, nextDue, anchorDay, paused` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover rollover, overspending, moves, splits, month-end bills, shortfalls and CSV
escaping. Flow tests move money, log and restore an expense, and pay a bill.

## Limitations

- The default backend is a mock server on the device. Accounts and data stay local.
- No bank connection: expenses are entered by hand and "on my bank statement" is a manual mark.
- Alerts appear inside the app; no push notifications are sent.
- One currency symbol at a time, without conversion.
