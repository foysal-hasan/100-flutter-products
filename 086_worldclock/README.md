# WorldClock

Know what time it is, who is awake and when to meet, in 61 cities.

## Features

**Clocks**
- Live day and night map of the world, computed from the position of the sun
- Analogue and digital clocks for 61 cities, with pins, personal labels and three sort orders
- Day and night view that scrubs 24 hours back or forward
- City page with sunrise, sunset, daylight length, offset and next clock change
- Daylight-saving rules for Europe, North America, Australia and New Zealand

**Team and meetings**
- People with a city, working hours, workdays and night shifts
- Availability at a glance: working, off hours, day off or likely asleep
- Slot finder that ranks every half hour of a day by who is at work and who is asleep
- Meetings with attendees, notes, weekly or fortnightly repeats and overlap warnings
- Repeating meetings keep their time in one city and show when they move for you
- Invite text with every local time, ready to paste

**Alarms and timing**
- Alarms on any city's clock, with weekday repeats, snooze and next-ring preview
- Several countdowns side by side, plus editable presets
- Stopwatch that keeps running when you leave, with saved runs, lap statistics and CSV copy
- Time converter for any date, including times that clocks skip

**Everyday details**
- Updates inbox for meetings within a day, clock changes and shifted meetings
- Undo after every delete
- 12 or 24-hour time, seconds, home city, working hours, week start and snooze length

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_clocks.png" alt="Clocks" width="200"><br><sub>Clocks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_day_and_night.png" alt="Day and night" width="200"><br><sub>Day and night</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_city_detail.png" alt="City detail" width="200"><br><sub>City detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_add_city.png" alt="Add city" width="200"><br><sub>Add city</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_meetings.png" alt="Meetings" width="200"><br><sub>Meetings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_meeting_detail.png" alt="Meeting detail" width="200"><br><sub>Meeting detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_find_a_time.png" alt="Find a time" width="200"><br><sub>Find a time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_invite_people.png" alt="Invite people" width="200"><br><sub>Invite people</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_team.png" alt="Team" width="200"><br><sub>Team</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_person_detail.png" alt="Person detail" width="200"><br><sub>Person detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_edit_person.png" alt="Edit person" width="200"><br><sub>Edit person</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_alarms.png" alt="Alarms" width="200"><br><sub>Alarms</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_edit_alarm.png" alt="Edit alarm" width="200"><br><sub>Edit alarm</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_tools.png" alt="Tools" width="200"><br><sub>Tools</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_timers.png" alt="Timers" width="200"><br><sub>Timers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_timer_ringing.png" alt="Timer ringing" width="200"><br><sub>Timer ringing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_stopwatch.png" alt="Stopwatch" width="200"><br><sub>Stopwatch</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_stopwatch_run.png" alt="Stopwatch run" width="200"><br><sub>Stopwatch run</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_time_converter.png" alt="Time converter" width="200"><br><sub>Time converter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_clock_changes.png" alt="Clock changes" width="200"><br><sub>Clock changes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_clocks_dark.png" alt="Clocks dark" width="200"><br><sub>Clocks dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account is needed. Sample cities, people and meetings load on first launch.

## Architecture

```
lib/
  core/            REST client, mock server, theme, shared widgets
  domain/          cities, sun, availability, slot ranking, alarms, notices
  data/            city catalogue, JSON mappers, repositories, sample data
  presentation/
    cubits/        preferences, stopwatch, countdowns, ringer
    pages/         one file per screen
    widgets/       map, clocks, strips, pickers
```

Business rules are plain Dart with no Flutter widgets. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/cities` | `id, name, country, offsetMinutes, latitude, longitude, region, dst, label, pinned` |
| `/people` | `id, name, role, cityId, workStart, workEnd, workdays[], notes` |
| `/meetings` | `id, title, startUtc, durationMinutes, anchorCityId, personIds[], repeat, notes` |
| `/alarms` | `id, label, hour, minute, cityId, weekdays[], isEnabled` |
| `/timer_presets` | `id, label, seconds` |
| `/stopwatch_sessions` | `id, name, recordedAt, lapsMs[]` |

Times of day are minutes after local midnight. Weekdays follow ISO: Monday is 1.
Running timers, the stopwatch and preferences stay on the device.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover daylight-saving gaps and overlaps, sunrise, night shifts, slot ranking,
repeating meetings, conflicts, alarms and countdowns. The screenshot tour opens every
screen on a large and a small phone and fails on overflow.

## Limitations

- Data is stored by an in-app mock server until you connect a backend.
- Alarms and timers ring on screen while the app is open. There is no sound and no
  background notification.
- Meetings are not synced with the phone calendar, and invites are not sent.
- Daylight-saving rules are built in for the regions above. Other cities use a fixed offset.
