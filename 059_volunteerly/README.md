# Volunteerly

Find shifts that fit your week, show up, and see what your time achieved.

## Features

**Impact**
- A tree that grows one leaf per hour given, with a yearly goal and the pace needed to reach it
- Outcomes such as trees planted and meals served, scaled to the hours you worked
- Eight badges, monthly chart, hours by cause, and entries you log yourself

**Finding work**
- Activities ranked by causes, skills, free slots in your week and distance, with the reasons shown
- Search plus filters for distance, weekend, places left and saved; four sort orders
- Verified group profiles with coordinator, followers and your hours with them

**Shifts**
- Booking checks overlaps and a ten-hour daily limit
- Full shifts have a waiting list. You can take a place once enough open up for everyone ahead
- Check-in opens 30 minutes early; check-out counts quarter hours
- Cancelling is free until 24 hours before. Later cancellations lower your reliability
- Hours enter a 48-hour review by the group, then count for your certificate
- Certificate for any period, copied as text

**Organising**
- Create and edit neighbourhood activities with shifts, skills and things to bring
- Sign-up roster and attendance after the shift

**Crew**
- Shared monthly target, standings and updates with cheers
- Mute, block and report members, updates and activities
- Inbox with things to do first and news below

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_impact.png" alt="Impact" width="200"><br><sub>Impact</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_badges.png" alt="Badges" width="200"><br><sub>Badges</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_hours.png" alt="Hours" width="200"><br><sub>Hours</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_certificate.png" alt="Certificate" width="200"><br><sub>Certificate</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_log_hours.png" alt="Log hours" width="200"><br><sub>Log hours</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_what_suits_you.png" alt="What suits you" width="200"><br><sub>What suits you</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_organisation.png" alt="Organisation" width="200"><br><sub>Organisation</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_shifts.png" alt="Shifts" width="200"><br><sub>Shifts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_shift.png" alt="Shift" width="200"><br><sub>Shift</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_confirm_hours.png" alt="Confirm hours" width="200"><br><sub>Confirm hours</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_organise.png" alt="Organise" width="200"><br><sub>Organise</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_attendance.png" alt="Attendance" width="200"><br><sub>Attendance</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_crew.png" alt="Crew" width="200"><br><sub>Crew</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_member.png" alt="Member" width="200"><br><sub>Member</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_muted_and_blocked.png" alt="Muted and blocked" width="200"><br><sub>Muted and blocked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_impact_dark.png" alt="Impact dark" width="200"><br><sub>Impact dark</sub></td></tr>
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
  core/           REST client, mock server, session, theme, shared widgets
  domain/         opportunities, commitments, matching, impact, crew, notices
  data/           JSON mappers and seed records
  presentation/   settings cubit, shared actions, pages, widgets
```

`Field` is a read-only snapshot of all collections for the signed-in volunteer. Booking, check-in and review rules are plain functions in `domain/commitment.dart`. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/organisations` | id, name, about, cause, place, coordinator, since, verified, followers, followed |
| `/opportunities` | id, title, organisationId, hostId, cause, about, place, distanceKm, minAge, skills[], bring[], impactUnit, impactPerHour, saved, shifts[{id, start, hours, capacity, taken, waiting}] |
| `/commitments` | id, opportunityId, shiftId, title, group, cause, start, hours, status, waitPosition, checkedInAt, submittedAt, lateCancel, impact, impactUnit, note |
| `/profile` | id, skills[], causes[], slots[{weekday, part}], maxDistanceKm |
| `/crews` | id, name, motto, memberIds[], monthlyGoal, joined |
| `/updates` | id, memberId, title, cause, hours, at, message, cheers, cheered |
| `/signups` | id, opportunityId, shiftId, memberId, attended |
| `/members` | id, name, handle, bio, joinedAt |
| `/bonds` | id, memberId, kind (`mute`, `block`), since |
| `/reports` | id, target, targetId, reason, note, createdAt |

`taken`, `waiting`, `followers` and `cheers` exclude the caller. `/commitments` and `/profile` belong to the caller. Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Groups, activities and crew members are sample data. Nobody reviews hours; they count after 48 hours without an objection.
- Check-in relies on time only. Location is not verified, and distances are fixed values.
- The certificate is plain text, not a signed document.
- Reminders appear in the inbox; there are no push notifications.
