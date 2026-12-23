# VaultBank

A digital bank that keeps every plan in its own vault and looks twice before money leaves.

## Features

**Accounts**
- Total balance, balance history and account details, with one tap to hide every figure
- Monthly statements with opening, closing and running balances, copied as CSV

**Vaults**
- Savings goals with target, date and the monthly amount needed
- Deposits, withdrawals and round-ups collected from card purchases
- Closing a vault pays the savings back first

**Payments**
- Payees with favourites, history and account number checks
- Send money with review, receipt and "pay again"
- Moves between own accounts
- Scheduled payments: once, weekly or monthly, with pause, retry and month-end handling
- Protection: daily limit, a cap for payees added in the last 24 hours, duplicate and first-payment warnings

**Cards**
- Freeze, monthly limits and switches for online, contactless and cash
- Virtual cards and plastic orders with name and colour
- Lost cards are cancelled and replaced with the same settings

**Overview**
- History with search, category chips and filters for period, account, card and amount
- Private notes, categories and problem reports with progress for card purchases
- Insights per month and category
- Inbox for incoming money, large payments, failed payments, expiring cards and reached goals

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_safety.png" alt="Onboarding safety" width="200"><br><sub>Onboarding safety</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_account.png" alt="Account" width="200"><br><sub>Account</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_statement.png" alt="Statement" width="200"><br><sub>Statement</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_vault.png" alt="Vault" width="200"><br><sub>Vault</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_vault_deposit.png" alt="Vault deposit" width="200"><br><sub>Vault deposit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_new_vault.png" alt="New vault" width="200"><br><sub>New vault</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_cards.png" alt="Cards" width="200"><br><sub>Cards</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_card_security.png" alt="Card security" width="200"><br><sub>Card security</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_new_card.png" alt="New card" width="200"><br><sub>New card</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_pay.png" alt="Pay" width="200"><br><sub>Pay</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_payee.png" alt="Payee" width="200"><br><sub>Payee</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_new_payee.png" alt="New payee" width="200"><br><sub>New payee</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_send.png" alt="Send" width="200"><br><sub>Send</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_review.png" alt="Review" width="200"><br><sub>Review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_receipt.png" alt="Receipt" width="200"><br><sub>Receipt</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_move.png" alt="Move" width="200"><br><sub>Move</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_schedule.png" alt="Schedule" width="200"><br><sub>Schedule</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_history_filters.png" alt="History filters" width="200"><br><sub>History filters</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_transaction.png" alt="Transaction" width="200"><br><sub>Transaction</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_report_problem.png" alt="Report problem" width="200"><br><sub>Report problem</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_problem_status.png" alt="Problem status" width="200"><br><sub>Problem status</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_insights_category.png" alt="Insights category" width="200"><br><sub>Insights category</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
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
  domain/         entities and rules: Bank, PaymentPolicy, Statement, Vault,
                  BankCard, ScheduledPayment, Dispute, notices, filter
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets, artwork
```

`PaymentsCubit` is the only place that moves money. It updates balance and history together and rolls back when one of them fails. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/accounts` | `id, name, number, balance` |
| `/vaults` | `id, name, icon, saved, target, deadline, roundUpsFrom` |
| `/cards` | `id, label, number, expiry, accountId, monthlyLimit, color, isVirtual, isFrozen, isCancelled, allowsOnline, allowsContactless, allowsCash` |
| `/transactions` | `id, accountId, title, category, amount, date, note, cardId, payeeId, vaultId` |
| `/payees` | `id, name, bank, number, addedAt, isFavourite` |
| `/scheduled` | `id, payeeId, accountId, amount, frequency, day, nextDate, note, failedOn, isPaused` |
| `/disputes` | `id, transactionId, reason, openedAt, details, isClosed` |

A production bank must enforce balances and limits on the server. Replace the calls in `PaymentsCubit` with one transfer endpoint and keep the client checks for quick feedback.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- Everything is simulated by a mock backend inside the app. No real money, card or bank is involved.
- Card and account numbers are made up; card numbers use a range no network issues.
- Card limits, freezing and channels are stored but there is no terminal to decline a purchase.
- Scheduled payments run when the app opens, not in the background.
- Problem reports stay in review; no decision arrives.
- There are no push notifications and no biometric lock.
