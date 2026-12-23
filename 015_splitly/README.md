# Splitly

Shared costs without the spreadsheet: split any bill fairly, settle with the fewest payments and stay friends.

## Features

**Groups**
- Trips, flats, events and clubs, each with its own colour, people and currency
- Balance on every card, filters for owed, owing and settled groups
- Archive finished groups; members with open money cannot leave

**Expenses**
- Five ways to split: equally, exact amounts, percent, parts, or item by item from the receipt
- Tax and tip follow each person's share of the items; no cent is ever lost
- One or several payers
- Categories, notes, comments, edit, delete with undo
- Repeating expenses, weekly or monthly, with pause and stop

**Settling**
- Balance bars per member
- Combined debts for the fewest payments, or every debt as it arose
- Full or partial payments with method and note

**Friends**
- One balance per person over all groups; currencies are never mixed
- Ready-to-send reminders in two tones, at most one per person and day

**Overview**
- Activity feed with what each event means for you, unread badge
- Your share by month, category and group
- Trip cost per day, who paid and who used how much
- Search over all groups by text, person, receipt item, group and category
- Group export as CSV with everyone's balance

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_simplify.png" alt="Onboarding simplify" width="200"><br><sub>Onboarding simplify</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_groups.png" alt="Groups" width="200"><br><sub>Groups</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_group.png" alt="Group" width="200"><br><sub>Group</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_group_balances.png" alt="Group balances" width="200"><br><sub>Group balances</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_group_stats.png" alt="Group stats" width="200"><br><sub>Group stats</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_expense.png" alt="Expense" width="200"><br><sub>Expense</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_new_expense.png" alt="New expense" width="200"><br><sub>New expense</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_split_percent.png" alt="Split percent" width="200"><br><sub>Split percent</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_split_items.png" alt="Split items" width="200"><br><sub>Split items</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_payers.png" alt="Payers" width="200"><br><sub>Payers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_settle_up.png" alt="Settle up" width="200"><br><sub>Settle up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_settled.png" alt="Settled" width="200"><br><sub>Settled</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_payment.png" alt="Payment" width="200"><br><sub>Payment</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_repeating.png" alt="Repeating" width="200"><br><sub>Repeating</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_new_group.png" alt="New group" width="200"><br><sub>New group</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_friends.png" alt="Friends" width="200"><br><sub>Friends</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_friend.png" alt="Friend" width="200"><br><sub>Friend</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_groups_dark.png" alt="Groups dark" width="200"><br><sub>Groups dark</sub></td></tr>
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
  domain/         split engine, balances and debts, TabBook, statistics,
                  activity, reminders, CSV export
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets, artwork
```

All money is stored in whole cents. Balances and debts are never saved; `TabBook` derives them from expenses and payments. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/people` | `id, name, contact` |
| `/groups` | `id, name, kind, color, members, currency, simplifies, isArchived` |
| `/expenses` | `id, groupId, title, category, paidBy {person: cents}, shares {person: cents}, date, createdBy, split {mode, values, items [{name, cents, sharedBy}]}, note, repeatId` |
| `/payments` | `id, groupId, from, to, cents, date, method, note` |
| `/comments` | `id, expenseId, author, text, date` |
| `/repeating` | `id, template` (an expense)`, frequency, day, nextDate, isPaused` |

The signed-in user has the id `me` in every collection. A shared backend should map it to the real user id.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- The backend is a mock on this device. Other people do not see your groups, and their comments are sample data.
- Payments are only recorded; no money moves.
- Reminders are copied as text, not sent.
- Currencies are not converted, so a group keeps the currency of its first expense.
- Repeating expenses are added when the app opens.
