# SleepWell

A sleep diary where every night is a moon, and your own habits explain why some are fuller than others.

## Features

**Tonight**
- Bedtime worked out from your wake-up time, sleep goal and sleep debt
- Wind-down checklist with a start time per step, drag to reorder
- Sleep mode: a dim bedside clock that survives closing the app and opens the morning check-in

**Diary**
- Bed and wake times, time to fall asleep, awakenings, ten habit tags, rating and notes
- Moon calendar, search, filter by habit, sorting, undo after delete
- Naps with advice on late or long ones
- Dream journal linked to the night, with vividness and lucid dreams

**Insight**
- Night score from length, efficiency and how it felt
- What affects your sleep: scores with and without each habit
- Two-week sleep debt, repaid by naps and longer nights
- Weekly reports compared to the week before, bedtime regularity and free-day shift
- Notices for wind-down time, debt, reports and best nights, plus CSV export

**Bedtime tools**
- Separate wake times for work and free days on a 24-hour dial
- Sleep-cycle calculator from either end of the night

**Account and settings**
- Sign in, sign up, profile, data export, light and dark mode, sleep plan

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_habits.png" alt="Onboarding habits" width="200"><br><sub>Onboarding habits</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_wind_down.png" alt="Wind down" width="200"><br><sub>Wind down</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_sleep_mode.png" alt="Sleep mode" width="200"><br><sub>Sleep mode</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_log_sleep.png" alt="Log sleep" width="200"><br><sub>Log sleep</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_night.png" alt="Night" width="200"><br><sub>Night</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_diary.png" alt="Diary" width="200"><br><sub>Diary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_log_nap.png" alt="Log nap" width="200"><br><sub>Log nap</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_dreams.png" alt="Dreams" width="200"><br><sub>Dreams</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_dream.png" alt="Dream" width="200"><br><sub>Dream</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_bedtime.png" alt="Bedtime" width="200"><br><sub>Bedtime</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_cycle_calculator.png" alt="Cycle calculator" width="200"><br><sub>Cycle calculator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_trends.png" alt="Trends" width="200"><br><sub>Trends</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_habits.png" alt="Habits" width="200"><br><sub>Habits</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_sleep_debt.png" alt="Sleep debt" width="200"><br><sub>Sleep debt</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_weekly_report.png" alt="Weekly report" width="200"><br><sub>Weekly report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_notices.png" alt="Notices" width="200"><br><sub>Notices</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_home_light.png" alt="Home light" width="200"><br><sub>Home light</sub></td></tr>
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
  domain/         nights, schedule, analysis (pure Dart rules)
  data/           JSON mappers, repositories, device storage, seed data
  presentation/   cubits, pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/nights` | `id, bedtime, wakeTime, quality (1-5), latency, awakenings, awakeMinutes, factors[], note` |
| `/naps` | `id, start, minutes` |
| `/dreams` | `id, date, title, text, vividness (1-5), lucid` |
| `/routine` | `id, title, minutes, position` |
| `/routinelogs` | `id (yyyy-MM-dd), done[step id]` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Covers scoring, overlaps, bedtime planning after midnight, debt, habit effects, reports and sleep mode, plus every screen on two phone sizes.

## Limitations

- The app does not measure sleep. Stages are estimated from your times and answers.
- Sleep mode is a clock, not an alarm; set your alarm in the system clock.
- Notices appear inside the app only. No system notifications are sent.
- The bundled backend is a simulation stored on the device; nothing syncs until you connect a server.
- It is a diary, not a medical device.
