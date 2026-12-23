# TrailMark

Hiking companion that reads the climb, plans around daylight, follows the route and remembers every hike.

## Features

**Find a trail**
- 14 trails in five regions with search, sorting and filters for level, length, season and nine features
- Scenery drawn from each trail's own elevation profile
- Topographic map linked to a draggable profile with altitude, slope and waypoints
- Recent condition reports (muddy, icy, blocked, closed) flagged on cards and plans

**Plan**
- Naismith time estimates for your own pace
- Daylight check with sunrise, sunset and the latest safe start
- Packing list generated from people, season, terrain and finish time
- One hike per day; edit, delete with undo, or start straight from the plan

**Hike and log**
- Follow mode with position, next waypoint, arrival time and sunset warning; pause, resume or end early
- Log with notes, effort, search and sorting, plus comparison with your best time
- Weekly goal, week streak, six-month chart, personal bests
- Eight trophies and joinable challenges

**Community and lists**
- Reviews (one per trail, after a logged hike) and condition reports
- Custom lists with totals, rename and undo
- Inbox for upcoming plans, trail warnings, challenges and reviews

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_daylight.png" alt="Onboarding daylight" width="200"><br><sub>Onboarding daylight</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_trail_detail.png" alt="Trail detail" width="200"><br><sub>Trail detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_trail_map.png" alt="Trail map" width="200"><br><sub>Trail map</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_conditions.png" alt="Conditions" width="200"><br><sub>Conditions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_save_to_list.png" alt="Save to list" width="200"><br><sub>Save to list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_live_hike.png" alt="Live hike" width="200"><br><sub>Live hike</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_hike_summary.png" alt="Hike summary" width="200"><br><sub>Hike summary</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_plans.png" alt="Plans" width="200"><br><sub>Plans</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_plan_detail.png" alt="Plan detail" width="200"><br><sub>Plan detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_plan_form.png" alt="Plan form" width="200"><br><sub>Plan form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_log.png" alt="Log" width="200"><br><sub>Log</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_awards.png" alt="Awards" width="200"><br><sub>Awards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_lists.png" alt="Lists" width="200"><br><sub>Lists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_list_detail.png" alt="List detail" width="200"><br><sub>List detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_explore_dark.png" alt="Explore dark" width="200"><br><sub>Explore dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         trails and filters, plans and daylight, log and awards, community rules, inbox
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (settings, live walk), pages, widgets and painters
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/trails` | id, name, region, about, km, difficulty, shape, features, elevation, waypoints (km, name, kind), firstMonth, lastMonth, trailhead |
| `/lists` | id, name, trailIds |
| `/plans` | id, trailId, start, people, note, packed |
| `/hikes` | id, trailId, trailName, km, gain, summit, minutes, date, effort, note, finished |
| `/challenges` | id, title, kind, target, start, end, joined |
| `/reviews` | id, trailId, author, stars, text, date, mine |
| `/conditions` | id, trailId, status, note, author, date, mine |

`elevation` lists altitudes in metres at even spacing. A server should derive `mine` from the token.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover elevation maths, filters, daylight, packing, streaks, challenges and reports.
Flow tests walk a whole trail and manage a plan.

## Limitations

- Trails, regions and reviews are fictional, and maps are schematic drawings, not surveyed routes.
- Follow mode simulates your position from pace and slope at twenty times real speed. No GPS is used.
- Sunrise and sunset are approximated for 47 degrees north. Do not rely on them for safety.
