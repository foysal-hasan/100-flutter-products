# LoanLens

Understand a loan before you sign it, and get rid of the ones you have.

## Features

**Calculator**
- Solve for the payment, the amount you can borrow or the time it takes
- Sliders for exploring, plus exact entry by tapping any value
- Fees, interest-only months and a final payment (balloon)
- Schedule in whole cents by calendar year, with a chosen first month and CSV export
- Monthly extras and one-off payments with the interest and time they save
- The last calculation is remembered

**My loans**
- Track real loans: balance, progress, next instalment, overdue warnings, debt-free date
- Every payment is split into interest and principal; extras reduce the debt only
- Interest rate changes from a chosen day on
- Payment limits: at least the interest, at most what clears the loan
- Payment calendar for the next twelve months

**Plan**
- Payoff order over all loans: highest rate or smallest debt first, with an adjustable monthly extra
- Honest comparison of both orders against paying as agreed
- Refinance check with fees, side-by-side figures and the month the costs are earned back
- Affordability from income, savings and running loans, in three comfort levels

**Compare**
- Library of saved offers with search and sorting
- Two or three offers side by side: instalment, interest, fees, true yearly cost, balance chart
- Turn a signed offer into a tracked loan

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_plan.png" alt="Onboarding plan" width="200"><br><sub>Onboarding plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_calculator.png" alt="Calculator" width="200"><br><sub>Calculator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_calculator_amount.png" alt="Calculator amount" width="200"><br><sub>Calculator amount</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_special_terms.png" alt="Special terms" width="200"><br><sub>Special terms</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_schedule.png" alt="Schedule" width="200"><br><sub>Schedule</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_pay_extra.png" alt="Pay extra" width="200"><br><sub>Pay extra</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_save_loan.png" alt="Save loan" width="200"><br><sub>Save loan</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_my_loans.png" alt="My loans" width="200"><br><sub>My loans</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_loan_detail.png" alt="Loan detail" width="200"><br><sub>Loan detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_record_payment.png" alt="Record payment" width="200"><br><sub>Record payment</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_add_loan.png" alt="Add loan" width="200"><br><sub>Add loan</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_payment_calendar.png" alt="Payment calendar" width="200"><br><sub>Payment calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_payoff_plan.png" alt="Payoff plan" width="200"><br><sub>Payoff plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_refinance.png" alt="Refinance" width="200"><br><sub>Refinance</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_affordability.png" alt="Affordability" width="200"><br><sub>Affordability</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_saved_loans.png" alt="Saved loans" width="200"><br><sub>Saved loans</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_comparison.png" alt="Comparison" width="200"><br><sub>Comparison</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_offer.png" alt="Offer" width="200"><br><sub>Offer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_my_loans_dark.png" alt="My loans dark" width="200"><br><sub>My loans dark</sub></td></tr>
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
  core/            REST client, mock server, theme, shared widgets
  domain/          loan (amortisation, solvers, true cost), debt (ledger), planning, money
  data/            REST repositories and JSON mapping, demo seed
  presentation/    cubits (calculator, preferences), pages, widgets
```

`DebtView` replays recorded payments to derive balance, interest and due dates, so correcting an old
payment corrects everything after it. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/loans` (saved offers) | `id, name, principal, annualRate, months, fee, interestOnlyMonths, finalPayment` |
| `/debts` (tracked loans) | `id, name, lender, kind, openingBalance, annualRate, payment, firstDue, original?, rateChanges[{from, annualRate}]` |
| `/payments` | `id, debtId, amount, date, isExtra` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the instalment formula, cent rounding, special terms, solvers, the payment ledger,
month-end due dates, rate changes, payoff strategies, refinancing and affordability.

## Limitations

- Estimates, not financial advice. Lenders may count days or round differently.
- Interest is charged once per instalment on the balance at that time, not per day.
- Not connected to any bank; payments are recorded by hand and no money moves.
- Extra payments are assumed to be free of charge.
- Data stays on the device with the built-in mock server. Reminders appear in the app only.
