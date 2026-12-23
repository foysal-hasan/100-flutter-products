# StrideMap

Running log, training plan and shoe tracker for people who train towards a date.

## Features

**Record**
- Live run with a drawn route, countdown, pause, kilometre splits and distance goal
- Target pace guidance, or a live gap against your best time on a saved route
- Finish screen that names new personal bests, then effort, shoes, heart rate and notes
- Manual entry for treadmill and forgotten runs

**Plan**
- Weekly calendar of workouts that complete themselves when a matching run is saved
- Move, skip, edit or restore workouts; missed ones are flagged
- Plan builder: 3 to 5 runs a week up to race day, with easier weeks and a taper
- Races with countdown, predicted finish time, pace needed and linked result

**Understand**
- Pace-coloured route map, splits, elevation and records per run
- Weekly distance over 4, 8 or 12 weeks, week streak and training mix
- Best times for 1 to 21 km, with every improvement in between
- Search by title or notes; filter by type, shoes and distance; four sort orders; CSV copy

**Gear and routes**
- Distance per pair of shoes, wear warnings and weeks left at recent mileage
- Saved routes with a leaderboard of your own times

**Account**
- Activity inbox built from records, goals, shoe wear, missed workouts and races
- Kilometres or miles, weekly goal, first day of the week, light and dark themes

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_run_setup.png" alt="Run setup" width="200"><br><sub>Run setup</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_live_run.png" alt="Live run" width="200"><br><sub>Live run</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_finish_run.png" alt="Finish run" width="200"><br><sub>Finish run</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_workout.png" alt="Workout" width="200"><br><sub>Workout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_edit_workout.png" alt="Edit workout" width="200"><br><sub>Edit workout</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_plan_builder.png" alt="Plan builder" width="200"><br><sub>Plan builder</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_race.png" alt="Race" width="200"><br><sub>Race</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_edit_race.png" alt="Edit race" width="200"><br><sub>Edit race</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_runs.png" alt="Runs" width="200"><br><sub>Runs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_run_filter.png" alt="Run filter" width="200"><br><sub>Run filter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_run_detail.png" alt="Run detail" width="200"><br><sub>Run detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_log_run.png" alt="Log run" width="200"><br><sub>Log run</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_progress.png" alt="Progress" width="200"><br><sub>Progress</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_record.png" alt="Record" width="200"><br><sub>Record</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_shoes.png" alt="Shoes" width="200"><br><sub>Shoes</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_shoe_detail.png" alt="Shoe detail" width="200"><br><sub>Shoe detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_edit_shoes.png" alt="Edit shoes" width="200"><br><sub>Edit shoes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_route_detail.png" alt="Route detail" width="200"><br><sub>Route detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_today_light.png" alt="Today light" width="200"><br><sub>Today light</sub></td></tr>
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
  domain/         runs, records, plan matching, prediction, gear, activity
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets
```

Business rules are pure functions in `domain/`. Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/runs` | id, title, type, startedAt, distanceKm, seconds, splits[], elevation[], routeSeed, routeId, shoeId, effort, heartRate, notes, isManual |
| `/shoes` | id, name, brand, color, startKm, limitKm, retired |
| `/routes` | id, name, area, distanceKm, elevationGain, surface, seed, favorite |
| `/workouts` | id, date, type, distanceKm, targetPace, note, skipped |
| `/races` | id, name, location, date, distanceKm, targetSeconds, resultRunId |

Each supports list, create, replace and delete. Authentication uses `/auth/login` and `/auth/register`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover pace, records, weeks, plan matching and generation, shoe wear and export.
Screen tests open every page at two phone sizes.

## Limitations

- GPS is simulated: each real second advances a run by ten seconds along a generated shape.
- Maps are drawn illustrations, not map tiles.
- Predictions use Riegel's formula and calories are a weight-based estimate.
- No background recording, watch or heart rate sensor support.
