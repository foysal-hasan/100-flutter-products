# Moodlight

A mood journal that turns ten-second check-ins into patterns you can use.

## Features

**Check in**
- Five moods, words that fit them, activities, energy, sleep and a note
- Several check-ins a day, for today or any earlier day
- Your own activities with icons and groups; used ones are hidden, never lost

**Write and look back**
- Journal with search, filters by mood, activity, note and star, and CSV copy
- A question a day with reflections kept apart from check-ins
- Month calendar and a year in pixels; every day opens
- Memories: bright entries from earlier months return on Today

**Understand**
- Trend, mood mix and change against the period before
- Mood with and without each activity, by weekday and after short or long sleep
- Comparisons appear only with at least three days on each side
- Weekly goals per activity with eight-week history and streaks

**Calm**
- Three guided breathing patterns with mood before and after
- A personal support plan: people to call and things that help, offered after several low days

**Account**
- Moments inbox with weekly recaps, goals, streaks and memories
- PIN lock, three mood palettes (one for colour blindness), optional questions, light and dark themes

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_check_in.png" alt="Check in" width="200"><br><sub>Check in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_checked_in.png" alt="Checked in" width="200"><br><sub>Checked in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_day.png" alt="Day" width="200"><br><sub>Day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_month.png" alt="Month" width="200"><br><sub>Month</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_year.png" alt="Year" width="200"><br><sub>Year</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_filter.png" alt="Filter" width="200"><br><sub>Filter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_entry.png" alt="Entry" width="200"><br><sub>Entry</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_reflections.png" alt="Reflections" width="200"><br><sub>Reflections</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_write_reflection.png" alt="Write reflection" width="200"><br><sub>Write reflection</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_activities.png" alt="Activities" width="200"><br><sub>Activities</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_goals.png" alt="Goals" width="200"><br><sub>Goals</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_calm.png" alt="Calm" width="200"><br><sub>Calm</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_breathe.png" alt="Breathe" width="200"><br><sub>Breathe</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_support_plan.png" alt="Support plan" width="200"><br><sub>Support plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_moments.png" alt="Moments" width="200"><br><sub>Moments</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_pin.png" alt="Pin" width="200"><br><sub>Pin</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  core/           REST client, mock server, session, theme, shared widgets
  domain/         mood statistics, goals, search, breathing patterns, moments
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets
```

All statistics are pure functions in `domain/mood_stats.dart`.
Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/moods` | id, at, mood, activities[], emotions[], note, energy, sleepHours, isFavorite |
| `/activities` | id, name, icon, group, isArchived |
| `/goals` | id, activityId, perWeek, createdAt |
| `/reflections` | id, prompt, answer, at |
| `/sessions` | id, pattern, seconds, at, before, after |
| `/support` | id, kind, title, detail |

Each collection supports list, create, replace and delete.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover streaks, activity effects, sleep bands, goals, search, export, breathing steps, moments and prompts.
Flow tests cover a check-in and the PIN lock.

## Limitations

- The PIN is stored in app preferences. It hides the journal but does not encrypt it.
- No reminders or push notifications.
- Insights describe what was written. Moodlight does not diagnose, treat or replace professional help.
- Phone numbers in the support plan are copied, not dialled.
