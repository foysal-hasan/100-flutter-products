# Meetly

Meetings with a clock, a memory and a to-do list that gets done.

## Features

**Plan**
- Meetings with purpose, place, length, people and a timed agenda you can reorder
- Agenda templates, your own included
- Warnings when someone is already in another meeting and when topics need more time than planned

**Run**
- Live view with a countdown per topic, notes while you talk and the running cost
- Capture decisions, actions and parked topics without leaving the meeting
- The clock survives a restart

**Follow through**
- Minutes written for you, ready to copy
- Actions with owner, due date and urgency, grouped into overdue, today, this week and later
- Plan the next meeting: unfinished topics, parked topics and a review of open actions come along
- Inbox for meetings to wrap up, missing agendas, your late actions and people to chase

**Remember**
- Decision log with reasons; mark a decision as replaced and move between old and new
- Search meetings, topics, decisions and actions at once
- People with their open actions, punctuality and shared meetings

**Improve**
- Hours and cost of meetings, share that ended on time or with a result, ratings, most expensive meetings
- Preferences: default length, agenda reminder, default due date, cost per hour

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_meetings.png" alt="Meetings" width="200"><br><sub>Meetings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_past_meetings.png" alt="Past meetings" width="200"><br><sub>Past meetings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_meeting.png" alt="Meeting" width="200"><br><sub>Meeting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_live_meeting.png" alt="Live meeting" width="200"><br><sub>Live meeting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_capture_action.png" alt="Capture action" width="200"><br><sub>Capture action</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_closed_meeting.png" alt="Closed meeting" width="200"><br><sub>Closed meeting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_minutes.png" alt="Minutes" width="200"><br><sub>Minutes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_plan_next.png" alt="Plan next" width="200"><br><sub>Plan next</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_new_meeting.png" alt="New meeting" width="200"><br><sub>New meeting</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_follow_ups.png" alt="Follow ups" width="200"><br><sub>Follow ups</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_decisions.png" alt="Decisions" width="200"><br><sub>Decisions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_decision.png" alt="Decision" width="200"><br><sub>Decision</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_people.png" alt="People" width="200"><br><sub>People</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_person.png" alt="Person" width="200"><br><sub>Person</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_search.png" alt="Search" width="200"><br><sub>Search</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_templates.png" alt="Templates" width="200"><br><sub>Templates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_edit_template.png" alt="Edit template" width="200"><br><sub>Edit template</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_meetings_dark.png" alt="Meetings dark" width="200"><br><sub>Meetings dark</sub></td></tr>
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
  domain/          meetings, follow-ups, live session, scheduling, minutes, insights
  data/            JSON mapping, repositories, live clock storage and the mock seed
  presentation/    cubits, pages and widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/meetings` | `id`, `title`, `start`, `minutes`, `attendees` (person ids, `me` for the signed-in user), `place`, `purpose`, `notes`, `parked`, `seriesId`, `startedAt`, `endedAt`, `rating`, `agenda` [{`id`, `text`, `done`, `minutes`, `ownerId`, `notes`, `secondsSpent`}], `decisions` [{`id`, `text`, `reason`, `ownerId`, `replacedBy`}], `actions` [{`id`, `text`, `ownerId`, `due`, `completedAt`, `urgent`}] |
| `/people` | `id`, `name`, `role`, `email` |
| `/templates` | `id`, `name`, `purpose`, `topics` [{`text`, `minutes`}] |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover follow-up grouping, topic timing, double bookings, carry-over, minutes, insights and the inbox.

## Limitations

- Data lives in an on-device mock backend. Meetings are not shared between people.
- Nobody is invited or notified; minutes are copied, not sent.
- There is no calendar sync, video call or audio recording.
- Costs use one average rate per person.
