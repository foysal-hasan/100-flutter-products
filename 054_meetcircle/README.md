# MeetCircle

Local events with real seats, honest waitlists and people you meet more than once.

## Features

**Discover**
- Search by event, venue or street; filter by date, distance, price and free seats; sort by soonest, nearest or popular
- City map with a pin per event and a card carousel
- Event pages with place, price, host, circle, reviews and a warning when plans clash

**Join**
- Answer going or maybe and bring up to three guests; seats count everyone you bring
- Waitlist that moves in order and skips parties that do not fit yet
- Sign up for things to bring, ask questions, review the host within two weeks

**Host**
- Create, edit, repeat or cancel events, with a deadline for answers, a price at the door and a bring list
- Guest list with search, removal with undo, and check-in from one hour before the start
- Announcements, plus figures on arrivals, seats, ratings and money collected

**Circles**
- Open circles you can join at once, private circles with a question and approval
- Circle pages with members, next events and organiser tools

**Stay on top**
- Month calendar with upcoming and past plans
- Inbox for reminders, promotions from the waitlist, changes, cancellations, answers, questions and join requests

**Safety**
- Mute people, events or circles, block hosts and members, report events, circles, messages and people, review it all in Safety

**Preferences**
- Reminder time, clash warnings, first day of the week, kilometres or miles, light and dark mode

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_map.png" alt="Map" width="200"><br><sub>Map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_event.png" alt="Event" width="200"><br><sub>Event</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_event_talk.png" alt="Event talk" width="200"><br><sub>Event talk</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_rsvp.png" alt="Rsvp" width="200"><br><sub>Rsvp</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_host_event.png" alt="Host event" width="200"><br><sub>Host event</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_guest_list.png" alt="Guest list" width="200"><br><sub>Guest list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_plans.png" alt="Plans" width="200"><br><sub>Plans</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_circles.png" alt="Circles" width="200"><br><sub>Circles</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_circle.png" alt="Circle" width="200"><br><sub>Circle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_edit_circle.png" alt="Edit circle" width="200"><br><sub>Edit circle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_ask_to_join.png" alt="Ask to join" width="200"><br><sub>Ask to join</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_you.png" alt="You" width="200"><br><sub>You</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_edit_profile.png" alt="Edit profile" width="200"><br><sub>Edit profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_past_event.png" alt="Past event" width="200"><br><sub>Past event</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_member.png" alt="Member" width="200"><br><sub>Member</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_report.png" alt="Report" width="200"><br><sub>Report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_safety.png" alt="Safety" width="200"><br><sub>Safety</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_discover_dark.png" alt="Discover dark" width="200"><br><sub>Discover dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_map_dark.png" alt="Map dark" width="200"><br><sub>Map dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you).

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         events, attendance and waitlist, discovery, circles, inbox, host figures
  data/           JSON mappers and demo records
  presentation/
    cubits/       events and preferences
    pages/        one file per screen
    safety/       block, mute and report flows
    widgets/      cover art, city map, calendar, RSVP bar
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/events` | `id, title, about, category, place, startsAt, endsAt, hostId, capacity, circleId, priceCents, closesHoursBefore, rsvps, items, posts, reviews, cancelReason, changedAt` |
| `rsvps` (nested) | `memberId, status, at, guests, isCheckedIn, promotedAt` |
| `place` (nested) | `name, address, x, y` (kilometres from the city centre) |
| `/circles` | `id, name, about, category, area, organizerId, memberIds, requests, isPrivate, question` |
| `/members` | `id, name, bio, area, interests` |
| `/safety` | `id, kind (block, mute, report), targetId, targetName, createdAt, until, reason, note` |

The signed-in user has the id `me`. Seats and waitlists should also be enforced on the server.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens
every screen on two phone sizes.

## Limitations

- The city, its map and its venues are drawn and fictional. GPS and map services are not used.
- Other people do not react: new answers, questions and decisions on your requests come from the demo data.
- Reminders appear in the inbox. There are no push notifications and no calendar sync.
- No payments are taken; prices are collected by the host. Reports are stored but nobody reviews them.
