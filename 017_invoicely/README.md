# Invoicely

Estimates, time, invoices and payments for people who work for themselves.

## Features

**Invoices**
- Draft, sent, part paid, overdue, paid and cancelled states, derived from dates and payments
- Line items with quantity, rate and per-line tax, plus a discount before tax; every amount is
  rounded to cents
- Part payments with method and reference; a payment can never exceed what is owed
- Sending a waiting draft moves the due date so the client keeps the agreed days
- Payment reminders in three tones, prefilled and copied to the clipboard, one a day at most
- Duplicate, cancel without losing the number, delete drafts with undo
- Search, status filters with counts, four sort orders

**Before the invoice**
- Estimates with expiry, acceptance and one-tap conversion to an invoice
- Recurring schedules (monthly, quarterly, yearly) that catch up on missed periods
- Stopwatch that survives a restart, manual time as `1:30`, `1.5` or `90m`
- Expenses by category, optionally charged on to a client
- Unbilled time and costs drop onto the next invoice as merged lines and are then locked
- Catalogue of saved services

**Clients and reports**
- Client pages with balance, lifetime revenue, average days to pay, documents and unbilled work
- Profit over 3, 6 or 12 months, receivables by age, tax to set aside per quarter, best clients
- Activity history across the business, CSV export of all invoices

**Your business**
- Letterhead, tax number, payment details, invoice prefix, currency, default tax and terms

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_time.png" alt="Onboarding time" width="200"><br><sub>Onboarding time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_invoices.png" alt="Invoices" width="200"><br><sub>Invoices</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_invoice_paid.png" alt="Invoice paid" width="200"><br><sub>Invoice paid</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_invoice_part_paid.png" alt="Invoice part paid" width="200"><br><sub>Invoice part paid</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_add_payment.png" alt="Add payment" width="200"><br><sub>Add payment</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_payment_reminder.png" alt="Payment reminder" width="200"><br><sub>Payment reminder</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_new_invoice.png" alt="New invoice" width="200"><br><sub>New invoice</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_estimates.png" alt="Estimates" width="200"><br><sub>Estimates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_estimate_detail.png" alt="Estimate detail" width="200"><br><sub>Estimate detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_edit_estimate.png" alt="Edit estimate" width="200"><br><sub>Edit estimate</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_recurring.png" alt="Recurring" width="200"><br><sub>Recurring</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_recurring_schedule.png" alt="Recurring schedule" width="200"><br><sub>Recurring schedule</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_time.png" alt="Time" width="200"><br><sub>Time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_expenses.png" alt="Expenses" width="200"><br><sub>Expenses</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_edit_expense.png" alt="Edit expense" width="200"><br><sub>Edit expense</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_log_time.png" alt="Log time" width="200"><br><sub>Log time</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_billed_time.png" alt="Billed time" width="200"><br><sub>Billed time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_clients.png" alt="Clients" width="200"><br><sub>Clients</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_client_detail.png" alt="Client detail" width="200"><br><sub>Client detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_edit_client.png" alt="Edit client" width="200"><br><sub>Edit client</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_letterhead.png" alt="Letterhead" width="200"><br><sub>Letterhead</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_catalogue.png" alt="Catalogue" width="200"><br><sub>Catalogue</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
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
  domain/          client, document totals, invoice, estimate, recurring, work, reports, activity
  data/            REST repositories and JSON mapping, demo seed
  presentation/    cubits (business profile, timer), pages, widgets
```

Invoice status is never stored. `InvoiceView` combines an invoice with its payments and today's date,
so lists, reports and client pages always agree. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/clients` | `id, name, company, email, phone, address, hourlyRate, termDays` |
| `/invoices` | `id, number, clientId, items[{description, quantity, rate, taxable}], taxPercent, discountPercent, issued, due, sentOn?, voidedOn?, reminders[], note, estimateId?, recurringId?` |
| `/payments` | `id, invoiceId, amount, date, method, reference` |
| `/estimates` | `id, number, clientId, title, items[], taxPercent, discountPercent, issued, validUntil, answer, answeredOn?, invoiceId?, note` |
| `/recurring` | `id, title, clientId, items[], taxPercent, discountPercent, cadence, nextOn, anchorDay, termDays, paused` |
| `/time` | `id, clientId, task, minutes, rate, date, billable, invoiceId?` |
| `/expenses` | `id, vendor, category, amount, date, clientId?, invoiceId?` |
| `/catalogue` | `id, name, rate, unit, taxable` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Assign invoice numbers on the
server when several devices share an account.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover totals, status rules, payment limits, estimates, schedules, billing of work,
durations and reports. Flow tests settle an invoice in two payments, bill unbilled work and convert
an estimate.

## Limitations

- The default backend is a mock server on the device. Accounts and data stay local.
- No email is sent and no PDF is produced. "Sent" records a date; reminders go to the clipboard.
- Payments are recorded by hand. No bank or card processor is connected.
- Recurring drafts are created from the home tab, not in the background.
- One currency for the whole business.
- The business profile is stored in device preferences, not on the server.
