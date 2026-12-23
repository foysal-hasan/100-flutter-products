# Calendo

A personal calendar that understands plain sentences, handles repeating events properly and finds an hour that suits everyone.

## Features

**Views**
- Month grid with coloured event bars, swipe between months, tap the title to jump to any date
- Hour-by-hour schedule for one day, three days or a week, with side-by-side overlaps, an all-day strip and a current-time line
- Agenda of the coming weeks that loads more on request

**Events**
- Quick add: `Swim every saturday 8am at City Baths` becomes a repeating event with a place
- Timed, all-day and multi-day events with location, notes, several reminders and guests
- Repeat rules: daily, weekly on chosen weekdays, monthly and yearly, with intervals and an end date or count
- Edit or delete this event, this and future events, or the whole series, with undo
- Overlap warnings while editing, including later repeats of a series
- Templates for events you create often

**People and planning**
- Find a time: suggests free slots inside your working hours for you and selected guests, and copies your availability as text
- Contacts with usual busy hours, upcoming and past shared events
- Invitations with going, maybe and decline

**Inbox**
- Invitations, due reminders, overlapping events and missing guest replies, computed from your calendar and dismissible

**Organise**
- Colour calendars that can be hidden, renamed, exported, imported (iCalendar) and merged on deletion
- Search by title, place, notes or guest, filtered by period, calendar and guests
- Weekly time insights: load per day and calendar, time with others, longest free gap
- Preferences: week start, 12/24-hour time, default length and reminder, working hours

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_quick_add.png" alt="Onboarding quick add" width="200"><br><sub>Onboarding quick add</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_month.png" alt="Month" width="200"><br><sub>Month</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_schedule_day.png" alt="Schedule day" width="200"><br><sub>Schedule day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_schedule_week.png" alt="Schedule week" width="200"><br><sub>Schedule week</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_agenda.png" alt="Agenda" width="200"><br><sub>Agenda</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_calendars.png" alt="Calendars" width="200"><br><sub>Calendars</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_quick_add.png" alt="Quick add" width="200"><br><sub>Quick add</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_event_editor.png" alt="Event editor" width="200"><br><sub>Event editor</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_repeat.png" alt="Repeat" width="200"><br><sub>Repeat</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_event_detail.png" alt="Event detail" width="200"><br><sub>Event detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_edit_scope.png" alt="Edit scope" width="200"><br><sub>Edit scope</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_search.png" alt="Search" width="200"><br><sub>Search</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_find_a_time.png" alt="Find a time" width="200"><br><sub>Find a time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_people.png" alt="People" width="200"><br><sub>People</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_person.png" alt="Person" width="200"><br><sub>Person</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_templates.png" alt="Templates" width="200"><br><sub>Templates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_calendar_detail.png" alt="Calendar detail" width="200"><br><sub>Calendar detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_import.png" alt="Import" width="200"><br><sub>Import</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_month_dark.png" alt="Month dark" width="200"><br><sub>Month dark</sub></td></tr>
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
  domain/          events, recurrence, series edits, availability, quick add, iCalendar
  data/            JSON mappers, repositories and the mock seed
  presentation/    cubits, pages and widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/events` | `id`, `title`, `calendarId`, `start`, `end` (exclusive), `allDay`, `location`, `notes`, `recurrence` {`frequency`, `interval`, `weekdays`, `until`, `count`}, `excluded` (dates), `guests` {contact id: reply}, `reminders` (minutes), `organizerId`, `response` |
| `/calendars` | `id`, `name`, `color` (ARGB integer), `visible` |
| `/contacts` | `id`, `name`, `email`, `role`, `busy` [{`weekday`, `from`, `to` in minutes}] |
| `/templates` | `id`, `title`, `calendarId`, `minutes`, `location`, `notes` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover recurrence, series edits, quick add, availability, insights, the inbox and iCalendar.

## Limitations

- Data lives in an on-device mock backend; there is no sync with the system calendar.
- Reminders appear in the in-app inbox. No system notifications are scheduled.
- Guests are not contacted, so their replies do not change by themselves.
- Times are local. iCalendar entries with another named time zone are read as local time.
