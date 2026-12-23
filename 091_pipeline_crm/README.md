# Pipeline CRM

A sales workspace that shows what every deal is worth, what it is waiting for and who acts next.

## Features

**Sell**
- Pipeline as a swipeable stage board or a list, with search, sorting and filters by owner, source, value and health
- Deal page with stage track, next steps, contact, timeline, notes and quotes
- Close as won with the final value, or as lost with a reason that feeds the loss analysis
- Deal health: passed close date, too long without contact for its stage, or no next step

**Quote**
- Quote builder fed by a managed price list, with discount, tax and validity
- Discounts above 15% need a sales manager; expired quotes must be revised
- Accepting a quote wins the deal at the agreed net value

**People and activities**
- Linked contacts and companies with customer status, won and open value
- Duplicate check on email and phone
- Agenda with week strip; completing an activity records the outcome and offers the next step

**Manage**
- Roles: sales rep (own deals), sales manager (everything, approvals, targets, prices), read only
- Quarterly targets, leaderboard, monthly forecast, win rate by source, CSV export
- Inbox computed from live data and an audit trail of every change

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_pipeline_board.png" alt="Pipeline board" width="200"><br><sub>Pipeline board</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_pipeline_list.png" alt="Pipeline list" width="200"><br><sub>Pipeline list</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_deal_filters.png" alt="Deal filters" width="200"><br><sub>Deal filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_deal_overview.png" alt="Deal overview" width="200"><br><sub>Deal overview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_deal_timeline.png" alt="Deal timeline" width="200"><br><sub>Deal timeline</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_mark_lost.png" alt="Mark lost" width="200"><br><sub>Mark lost</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_new_deal.png" alt="New deal" width="200"><br><sub>New deal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_quote.png" alt="Quote" width="200"><br><sub>Quote</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_quote_builder.png" alt="Quote builder" width="200"><br><sub>Quote builder</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_contacts.png" alt="Contacts" width="200"><br><sub>Contacts</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_new_contact.png" alt="New contact" width="200"><br><sub>New contact</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_companies.png" alt="Companies" width="200"><br><sub>Companies</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_contact.png" alt="Contact" width="200"><br><sub>Contact</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_edit_contact.png" alt="Edit contact" width="200"><br><sub>Edit contact</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_company.png" alt="Company" width="200"><br><sub>Company</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_edit_company.png" alt="Edit company" width="200"><br><sub>Edit company</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_activities.png" alt="Activities" width="200"><br><sub>Activities</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_complete_activity.png" alt="Complete activity" width="200"><br><sub>Complete activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_plan_activity.png" alt="Plan activity" width="200"><br><sub>Plan activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_team_targets.png" alt="Team targets" width="200"><br><sub>Team targets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_price_list.png" alt="Price list" width="200"><br><sub>Price list</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_edit_price.png" alt="Edit price" width="200"><br><sub>Edit price</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/32_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Switch roles in Settings under "Working as".

## Architecture

```
lib/
  core/           REST client, mock backend, account, theme, widgets
  domain/         deals, quotes, health, forecast, access rules, inbox
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (preferences, SalesDesk use cases), pages, widgets
```

`SalesDesk` runs every change that touches several collections and writes the audit entry.
See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/deals` | id, title, contactId, companyId, ownerId, value, stage, closeDate, createdAt, lastTouch, source, closedAt, lossReason |
| `/companies` | id, name, industry, city, size |
| `/contacts` | id, name, companyId, role, email, phone, isDecisionMaker |
| `/activities` | id, dealId, ownerId, type, subject, due, completedAt, outcome |
| `/quotes` | id, number, dealId, status, discount, tax, createdAt, validUntil, lines[itemId, name, unit, priceCents, quantity] |
| `/catalog` | id, name, unit, priceCents, isActive |
| `/members` | id, name, target (the signed-in user is `me`) |
| `/notes` | id, dealId, author, text, at |
| `/audit` | id, kind, actor, summary, at, dealId |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- The backend is simulated on the device; team members are sample data and do not sync.
- The role is a local setting. A real backend must enforce permissions itself.
- "Mark as sent" records the status; the app does not send email or create PDFs.
- Changing the currency changes the symbol, not the amounts.
