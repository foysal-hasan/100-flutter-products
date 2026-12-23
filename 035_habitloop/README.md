# HabitLoop

A habit tracker that treats each day as a loop to close, and keeps your streak when life gets in the way.

## Features

**Habits**
- Three kinds: do it, reach an amount (8 glasses), stay under a limit (2 coffees)
- Schedules by weekday, some days a week, or every few days
- Triggers ("after brushing my teeth"), parts of the day, 16 icons, sorting and archive
- A library of ideas by theme that opens ready to adjust

**Every day**
- The loop: one coloured arc per habit, closing as you go, with the last seven days above it
- One-tap completion and counting, a log sheet for amounts, and corrections for past days
- Guided routines for morning, afternoon and evening
- Mood check-in with a one-line note

**Fair streaks**
- Excuse single days, or take a break from everything; streaks are neither lost nor inflated
- Weekly habits count weeks and do not nag while they can wait
- Habit strength: a score that grows with every success and forgives a single miss
- A day can start as late as 6:00 for people who go to bed after midnight

**Motivation**
- Challenges with a goal, a tolerance and a reward; lost as soon as they cannot be won, won as soon as they are
- Twelve badges, a sheet that celebrates a closed loop, and an inbox for streaks at risk, tight weeks and milestones

**Insights**
- Weekly review with comparison, perfect days, mood and advice
- Links between mood and habits, strength by weekday, 16-week heatmaps

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_log_amount.png" alt="Log amount" width="200"><br><sub>Log amount</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_routine.png" alt="Routine" width="200"><br><sub>Routine</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_check_in.png" alt="Check in" width="200"><br><sub>Check in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_habits.png" alt="Habits" width="200"><br><sub>Habits</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_new_habit.png" alt="New habit" width="200"><br><sub>New habit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_habit.png" alt="Habit" width="200"><br><sub>Habit</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_breaks.png" alt="Breaks" width="200"><br><sub>Breaks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_take_a_break.png" alt="Take a break" width="200"><br><sub>Take a break</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_challenges.png" alt="Challenges" width="200"><br><sub>Challenges</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_challenge.png" alt="Challenge" width="200"><br><sub>Challenge</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_new_challenge.png" alt="New challenge" width="200"><br><sub>New challenge</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_badges.png" alt="Badges" width="200"><br><sub>Badges</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_insights_mood.png" alt="Insights mood" width="200"><br><sub>Insights mood</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_weekly_review.png" alt="Weekly review" width="200"><br><sub>Weekly review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  domain/        habit, schedule, streaks, strength, challenge, insights, nudges (inbox), library
  data/          JSON mappers and the demo seed
  presentation/  cubits, pages (one file per screen), shared widgets
  core/          REST client, mock server, account, theme, charts
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/habits` | `id, name, icon, color, kind, target, unit, schedule{type, days[], count}, part, cue, createdAt, log{date: amount}, skips[], position, archived` |
| `/checkins` | `id (the date), day, mood, note` |
| `/challenges` | `id, habitId, title, start, days, goal, reward` |
| `/pauses` | `id, start, end, reason` |

Dates are `yyyy-MM-dd`. Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Sign-in uses `/auth/*`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover streaks for every schedule, excuses and breaks, amounts and limits, strength, challenges, mood links, the weekly review and the inbox. Flow tests count up an amount, walk through a routine and add a habit from the library. The screenshot tour opens every screen on two phone sizes.

## Limitations

- The default backend is simulated on the device; nothing is synchronised.
- Reminders appear in the inbox only. System notifications are not wired up.
- Steps, sleep and workouts are entered by hand; there is no health data connection.
- Changing a schedule applies to past days too.
