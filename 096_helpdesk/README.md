# HelpDesk

A support desk for small teams: a deadline-sorted queue, real SLA clocks, reusable answers and reports.

## Features

**Queue**
- Built-in views (all, mine, unassigned, SLA risk, solved) with live counts, plus your own saved views
- Filters for status, priority, topic, SLA state and assignee; four sort orders; search by number, tag or customer
- Bulk assign, prioritise and solve, each with undo

**Tickets**
- SLA countdown that stops while the customer is asked and can count office hours only
- Public replies, internal notes and logged phone or chat messages; a customer message reopens the ticket
- Merge two tickets of one customer, record satisfaction, and read the full audit trail

**Knowledge**
- Macros with `{customer}`, `{ticket}` and `{agent}` fields, live preview and a follow-up status
- Articles with drafts, publishing, votes and a review warning; matching articles are suggested on tickets

**Team and reports**
- Capacity, presence and load-based assignment, one ticket or the whole backlog at once
- SLA compliance, median reply and resolution times, daily volume, topics and agents over 7, 14 or 30 days; CSV copy
- Alerts for close deadlines, breaches, replies, unowned urgent work and poor ratings

**Roles**: agent, team lead and admin see different actions. Switch the role in Settings to try them.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_queue.png" alt="Queue" width="200"><br><sub>Queue</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_bulk_select.png" alt="Bulk select" width="200"><br><sub>Bulk select</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filter_queue.png" alt="Filter queue" width="200"><br><sub>Filter queue</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_ticket.png" alt="Ticket" width="200"><br><sub>Ticket</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_assign.png" alt="Assign" width="200"><br><sub>Assign</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_macros.png" alt="Macros" width="200"><br><sub>Macros</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_merge.png" alt="Merge" width="200"><br><sub>Merge</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_ticket_solved.png" alt="Ticket solved" width="200"><br><sub>Ticket solved</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_new_ticket.png" alt="New ticket" width="200"><br><sub>New ticket</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_customers.png" alt="Customers" width="200"><br><sub>Customers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_customer.png" alt="Customer" width="200"><br><sub>Customer</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_customer_form.png" alt="Customer form" width="200"><br><sub>Customer form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_article.png" alt="Article" width="200"><br><sub>Article</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_article_form.png" alt="Article form" width="200"><br><sub>Article form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_macro_form.png" alt="Macro form" width="200"><br><sub>Macro form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_team.png" alt="Team" width="200"><br><sub>Team</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_agent.png" alt="Agent" width="200"><br><sub>Agent</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_sla_targets.png" alt="Sla targets" width="200"><br><sub>Sla targets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_queue_dark.png" alt="Queue dark" width="200"><br><sub>Queue dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         tickets, SLA clock, views, assignment, merging, reports, alerts
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets; desk.dart joins the collections
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/tickets` | id, subject, customerId, priority, topic, channel, status, assigneeId, tags, createdAt, solvedAt, rating, mergedInto, messages[], events[], pauses[] |
| `/customers` | id, name, email, company, plan, since, phone, note |
| `/agents` | id, name, team, online, capacity |
| `/macros` | id, title, body, topic, statusAfter, uses |
| `/articles` | id, title, body, topic, authorId, updatedAt, published, helpful, unhelpful |
| `/policies` | id (priority), responseHours, resolutionHours, officeHoursOnly |
| `/views` | id, name, statuses, priorities, topics, slaStates, assigneeId, sort |

The signed-in agent is the record `a1`. A real server should return the agent id and role with the session
and enforce permissions itself; the checks in the app only shape the interface.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Replies are stored in the conversation. No email, chat or phone system is connected.
- Customer messages and ratings are entered by the agent.
- Alerts appear inside the app; there are no push notifications.
- Office hours are fixed to weekdays 9:00 to 18:00 in the device's time zone, without holidays.
- The role is a local setting for demonstration.
