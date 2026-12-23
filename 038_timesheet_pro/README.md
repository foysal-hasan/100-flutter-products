# Timesheet Pro

Time tracking for freelancers and small studios, from the first minute to the paid invoice.

## Features

**Track**
- One-tap timer that survives restarts, with task and note; switching projects logs the previous work
- Correct the start time of a running timer or discard it with undo
- Work past midnight is split between the two days
- Manual entries that start where the last one ended, with overlap warnings

**Timesheet**
- Weekly grid of hours per project and day against a weekly target
- Tap a cell to see its entries or add time
- Submit a week to lock it, reopen it when something needs fixing

**Bill**
- Projects with hourly rates, tasks, hour budgets and archive
- Clients with contact details, payment terms and billing history
- Expenses that can be passed on to the client
- Invoices built from unbilled time and expenses, with tax, numbering, draft, sent, overdue and paid states
- Invoiced work is locked; voiding an invoice releases it
- Copy an invoice as text

**Understand**
- Reports per week, month or quarter, grouped by project, client or task, compared with the previous period
- Billable share and value, CSV export
- Alerts for overlaps, budgets from 80 percent, overdue invoices, open weeks, long entries and forgotten timers

**Preferences:** currency symbol, rounding of billable time, default tax, weekly target, week start and start of day.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_timer.png" alt="Timer" width="200"><br><sub>Timer</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_start_timer.png" alt="Start timer" width="200"><br><sub>Start timer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_timer_running.png" alt="Timer running" width="200"><br><sub>Timer running</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_timesheet.png" alt="Timesheet" width="200"><br><sub>Timesheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_timesheet_day.png" alt="Timesheet day" width="200"><br><sub>Timesheet day</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_invoices.png" alt="Invoices" width="200"><br><sub>Invoices</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_new_invoice.png" alt="New invoice" width="200"><br><sub>New invoice</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_invoice.png" alt="Invoice" width="200"><br><sub>Invoice</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_projects.png" alt="Projects" width="200"><br><sub>Projects</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_project.png" alt="Project" width="200"><br><sub>Project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_edit_project.png" alt="Edit project" width="200"><br><sub>Edit project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_client.png" alt="Client" width="200"><br><sub>Client</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_edit_client.png" alt="Edit client" width="200"><br><sub>Edit client</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_entries.png" alt="Entries" width="200"><br><sub>Entries</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_edit_entry.png" alt="Edit entry" width="200"><br><sub>Edit entry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_expenses.png" alt="Expenses" width="200"><br><sub>Expenses</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_edit_expense.png" alt="Edit expense" width="200"><br><sub>Edit expense</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_timer_dark.png" alt="Timer dark" width="200"><br><sub>Timer dark</sub></td></tr>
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
  core/            REST client, mock server, account, theme, shared widgets
  domain/          entries, weeks, projects, expenses, invoices, reports, alerts
  data/            JSON mapping, repositories, timer storage and the mock seed
  presentation/    cubits, pages and widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/clients` | `id`, `name`, `contact`, `email`, `address`, `termsDays` |
| `/projects` | `id`, `name`, `clientId`, `rateCents`, `color` (ARGB integer), `tasks` (names), `budgetHours`, `archived` |
| `/entries` | `id`, `projectId`, `start`, `seconds`, `task`, `note`, `billable`, `invoiceId` |
| `/expenses` | `id`, `projectId`, `date`, `description`, `cents`, `billable`, `invoiceId` |
| `/invoices` | `id`, `number`, `clientId`, `issued`, `due`, `lines` [{`label`, `seconds`, `rateCents`, `cents`}], `taxPercent`, `stage`, `paidOn`, `note` |
| `/submissions` | `id` (first day of the week), `submittedAt` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`. A real backend should create an invoice and mark its entries in one transaction.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover rounding and tax, week locks, midnight splits, invoice contents and states, alerts, reports and CSV.

## Limitations

- Data lives in an on-device mock backend.
- Submitting a week locks it. There is no manager who approves it.
- Invoices are copied as text. No PDF, email or payment is produced.
- One currency symbol applies to all amounts; there is no conversion.
