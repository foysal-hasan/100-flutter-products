# Hydrate

A hydration coach that fills up with you: log in one tap, stay on pace, and see what your drinks really do.

## Features

**Today**
- Animated vessel with a pace mark that shows where you should be right now
- One-tap cups you define yourself, with undo
- Any drink, any amount, any time, counted by how much it hydrates
- Raise a single day's goal for exercise, heat or illness

**Plan**
- Goal planner based on weight and activity, with a goal history so past days never change
- Sip plan between waking and bedtime that spreads what is left and skips slots when you are ahead

**History and insights**
- Drop calendar, day pages with a timeline, and late entries for days you forgot
- 7, 14 and 30 day averages, weekday patterns and drink mix
- Caffeine tracker with daily limit, active amount, clearing time and a bedtime warning
- Awards, streaks and CSV export

**Drink library**
- 12 drinks with hydration, caffeine and sugar, plus your own
- Archive drinks you no longer use without losing history

**Settings**
- Millilitres or fluid ounces, day rhythm, caffeine limit, light and dark mode, data export and reset

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_drinks.png" alt="Onboarding drinks" width="200"><br><sub>Onboarding drinks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_today.png" alt="Today" width="200"><br><sub>Today</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_add_drink.png" alt="Add drink" width="200"><br><sub>Add drink</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_adjust_goal.png" alt="Adjust goal" width="200"><br><sub>Adjust goal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_reminders.png" alt="Reminders" width="200"><br><sub>Reminders</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_day.png" alt="Day" width="200"><br><sub>Day</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_insights_patterns.png" alt="Insights patterns" width="200"><br><sub>Insights patterns</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_goal.png" alt="Goal" width="200"><br><sub>Goal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_caffeine.png" alt="Caffeine" width="200"><br><sub>Caffeine</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_awards.png" alt="Awards" width="200"><br><sub>Awards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_drinks.png" alt="Drinks" width="200"><br><sub>Drinks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_drink_detail.png" alt="Drink detail" width="200"><br><sub>Drink detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_new_drink.png" alt="New drink" width="200"><br><sub>New drink</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_edit_cup.png" alt="Edit cup" width="200"><br><sub>Edit cup</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account is needed.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         hydration book, rhythm, reminders, caffeine, awards (pure Dart rules)
  data/           JSON mappers, repositories, preferences, seed data
  presentation/   cubits, pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Volumes are in millilitres.

| Collection | Fields |
|---|---|
| `/drinks` | `id, beverageId, ml, at` |
| `/beverages` | `id, name, factor, icon, color, caffeine, sugar, custom, archived` |
| `/cups` | `id, name, ml, beverageId` |
| `/goals` | `id (yyyy-MM-dd), from, ml` |
| `/boosts` | `id (yyyy-MM-dd), day, activeMinutes, hot, unwell` |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Covers goals over time, streaks, boosts, pace, reminder planning, caffeine decay and units, plus every screen on two phone sizes.

## Limitations

- The bundled backend is a simulation stored on the device; nothing syncs until you connect a server.
- Reminders are planned and shown inside the app. System notifications are not sent.
- Hydration shares and the caffeine half-life are general estimates, not medical advice.
- No smart-bottle or health-platform integration.
