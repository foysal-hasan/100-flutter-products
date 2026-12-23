# PulseFit

A strength coach in your pocket: plan the week, log every set, and know exactly what to lift next.

## Features

**Plan**
- Recurring weekly plan with done, missed, skipped and upcoming sessions
- Skip a single week, swap programs, or turn a day into rest
- Plan check that warns when a muscle group or your weekly goal is not covered

**Train**
- Live workout with wall-clock timing, rest countdown, warm-up sets and extra sets
- Load advice from your own log: add weight after a clean session, repeat after a miss, drop 10% after two
- Plate calculator for kilogram and pound bars
- Unfinished workouts survive closing the app and resume from the home tab
- Summary with new records, volume compared to last time, effort rating and notes

**Library**
- 25 exercises with technique cues; search by name, muscle or equipment and sort by use
- Your own exercises, with unique names and history protection
- Program builder with drag-to-reorder and per-exercise sets, reps, load and rest
- Ready-made programs can be copied and customised

**Progress**
- Eight-week charts of volume, minutes and workouts, plus weekly goal streaks
- Muscle map with sets per muscle and programs that fill the gaps
- Strength curve (estimated one-rep max) for every exercise
- Calendar history with search, filters and CSV export
- Weigh-ins with weekly trend and time to goal, milestones, and an inbox of records and missed days

**Account and settings**
- Sign in, sign up, profile, data export, light and dark mode
- Kilograms or pounds, weekly goal, goal weight and rest timer behaviour

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_train.png" alt="Train" width="200"><br><sub>Train</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_program.png" alt="Program" width="200"><br><sub>Program</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_live_set.png" alt="Live set" width="200"><br><sub>Live set</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_plate_calculator.png" alt="Plate calculator" width="200"><br><sub>Plate calculator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_rest_timer.png" alt="Rest timer" width="200"><br><sub>Rest timer</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_summary.png" alt="Summary" width="200"><br><sub>Summary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_programs.png" alt="Programs" width="200"><br><sub>Programs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_program_editor.png" alt="Program editor" width="200"><br><sub>Program editor</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_exercises.png" alt="Exercises" width="200"><br><sub>Exercises</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_exercise_detail.png" alt="Exercise detail" width="200"><br><sub>Exercise detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_new_exercise.png" alt="New exercise" width="200"><br><sub>New exercise</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_progress.png" alt="Progress" width="200"><br><sub>Progress</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_muscle_balance.png" alt="Muscle balance" width="200"><br><sub>Muscle balance</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_body.png" alt="Body" width="200"><br><sub>Body</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_weigh_in.png" alt="Weigh in" width="200"><br><sub>Weigh in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_milestones.png" alt="Milestones" width="200"><br><sub>Milestones</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_workout_detail.png" alt="Workout detail" width="200"><br><sub>Workout detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_train_light.png" alt="Train light" width="200"><br><sub>Train light</sub></td></tr>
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
  domain/         workouts, plan, coach, units, body, milestones (pure Dart rules)
  data/           JSON mappers, repositories, device storage, seed data
  presentation/   cubits, pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Loads are in kilograms.

| Collection | Fields |
|---|---|
| `/programs` | `id, title, level, focus, color, summary, custom, exercises[{name, muscle, sets, reps, weight, rest}]` |
| `/exercises` | `id, name, muscle, equipment, cues[], custom` |
| `/workouts` | `id, title, programId, date, seconds, notes, effort, sets[{exercise, weight, reps, warmUp}]` |
| `/plan` | `id, weekday, programId, since, skipped[]` |
| `/body` | `id, date, weight, bodyFat, waist` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Covers load advice, records, plan status, streaks, muscle volume, plates, units, body trend and the live session, plus every screen on two phone sizes.

## Limitations

- The bundled backend is a simulation stored on the device; nothing syncs until you connect a server.
- There are no system notifications. The rest timer vibrates only while the app is open.
- Exercise technique is text only; there are no videos.
- No Apple Health or Health Connect integration.
