# FastWindow

A calm fasting timer with a food and water diary. No calories, no weight.

## Features

**Timer**
- Live ring with elapsed time, time left and quarter marks
- Start now, or earlier with another length; adjust start and goal while it runs
- Notes along the way with how it feels, and an optional rating at the end
- Eating window that counts down to the next planned fast
- One-time safety page before the first fast, and a notice after 24 hours

**Diary**
- 24-hour dial per day with fasting time, meals and the current time
- Meals, snacks and drinks; anything eaten during a fast is marked
- Water with one-tap amounts, two-week chart and your own goal

**Plan**
- Length and start time for each weekday, with rest days and overlap warnings
- Ready-made plans from 12:12 to 18:6 for the whole week, with undo

**Look back**
- Month calendar, filters, detail pages, manual entry and CSV copy
- Validation stops overlapping, future and forgotten fasts
- Average length, goals reached, usual start, eating window, weekdays and feelings
- Streak that rest days do not break
- Challenges for fasts, water and meals with an end date

**Account**
- Updates for goals, planned fasts, challenges, water and weekly recaps
- Millilitres or ounces, seconds on or off, light and dark themes

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_timer.png" alt="Timer" width="200"><br><sub>Timer</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_adjust_fast.png" alt="Adjust fast" width="200"><br><sub>Adjust fast</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_fast_note.png" alt="Fast note" width="200"><br><sub>Fast note</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_end_fast.png" alt="End fast" width="200"><br><sub>End fast</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_eating_window.png" alt="Eating window" width="200"><br><sub>Eating window</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_safety.png" alt="Safety" width="200"><br><sub>Safety</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_diary.png" alt="Diary" width="200"><br><sub>Diary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_add_meal.png" alt="Add meal" width="200"><br><sub>Add meal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_water.png" alt="Water" width="200"><br><sub>Water</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_week_plan.png" alt="Week plan" width="200"><br><sub>Week plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_day_plan.png" alt="Day plan" width="200"><br><sub>Day plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_plans.png" alt="Plans" width="200"><br><sub>Plans</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_history.png" alt="History" width="200"><br><sub>History</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_fast_detail.png" alt="Fast detail" width="200"><br><sub>Fast detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_challenges.png" alt="Challenges" width="200"><br><sub>Challenges</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_week_recap.png" alt="Week recap" width="200"><br><sub>Week recap</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_timer_dark.png" alt="Timer dark" width="200"><br><sub>Timer dark</sub></td></tr>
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
  domain/         fast validation, schedule, statistics, intake, challenges
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets
```

Rules take the current time as an argument, so every date boundary is testable.
Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/fasts` | id, goalHours, start, end (null while running), feeling, note |
| `/notes` | id, fastId, at, feeling, text |
| `/schedule` | id (weekday 1 to 7), fastHours, startMinutes, isRest |
| `/drinks` | id, at, ml |
| `/meals` | id, at, kind, title, note |
| `/challenges` | id, kind, title, target, from, to |

Each collection supports list, create, replace and delete.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover validation, schedule across midnight, streaks with rest days, circular averages, day spans, challenges and updates.

## Limitations

- The timer uses the device clock and continues while the app is closed, but there are no notifications.
- Plans are 10 to 20 hours long, and a fast can be recorded up to 48 hours.
- Fasting is not right for everyone. The app gives no medical advice.
