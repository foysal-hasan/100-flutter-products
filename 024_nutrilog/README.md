# NutriLog

A calorie and macro diary that also plans the week, writes the shopping list and learns what you eat.

## Features

**Diary**
- Macro rings and a clear budget: target plus exercise minus eaten
- Foods, recipes, saved meals and quick adds, with servings or grams
- Repeat the day before, copy a meal to another day, save it as a meal, clear with undo
- Exercise with calorie estimates from your body weight

**Foods and recipes**
- 44 foods with a full nutrition label, favorites, most-used list and your own foods
- Recipe builder with weighed ingredients, live nutrition per serving and scaling when you cook for more
- See which recipes use a food and every time you logged it

**Plan**
- Plan meals for the next seven days
- Shopping list that splits recipes into ingredients, adds up equal foods and reopens an item when you plan more

**Insights**
- 7, 14 and 30 day averages with days on target, macro split and most-logged foods
- Fibre, sugar and sodium against general guidance, with top sources
- Weight trend that smooths out daily noise
- Highlights that point to days worth a look, and CSV export

**Targets**
- Calculator based on body, activity and pace, with a safety floor
- Changes apply from today; past days keep their targets

**Account and settings**
- Sign in, sign up, profile, data export, light and dark mode
- kcal or kJ, kilograms or pounds, exercise budget and goal weight

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_plan.png" alt="Onboarding plan" width="200"><br><sub>Onboarding plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_diary.png" alt="Diary" width="200"><br><sub>Diary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_add_to_dinner.png" alt="Add to dinner" width="200"><br><sub>Add to dinner</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_portion.png" alt="Portion" width="200"><br><sub>Portion</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_edit_entry.png" alt="Edit entry" width="200"><br><sub>Edit entry</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_add_exercise.png" alt="Add exercise" width="200"><br><sub>Add exercise</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_foods.png" alt="Foods" width="200"><br><sub>Foods</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_food_detail.png" alt="Food detail" width="200"><br><sub>Food detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_new_food.png" alt="New food" width="200"><br><sub>New food</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_recipes.png" alt="Recipes" width="200"><br><sub>Recipes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_recipe.png" alt="Recipe" width="200"><br><sub>Recipe</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_recipe_editor.png" alt="Recipe editor" width="200"><br><sub>Recipe editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_planned_day.png" alt="Planned day" width="200"><br><sub>Planned day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_shopping_list.png" alt="Shopping list" width="200"><br><sub>Shopping list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_nutrients.png" alt="Nutrients" width="200"><br><sub>Nutrients</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_weight.png" alt="Weight" width="200"><br><sub>Weight</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_targets.png" alt="Targets" width="200"><br><sub>Targets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_goal_calculator.png" alt="Goal calculator" width="200"><br><sub>Goal calculator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_highlights.png" alt="Highlights" width="200"><br><sub>Highlights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_diary_dark.png" alt="Diary dark" width="200"><br><sub>Diary dark</sub></td></tr>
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
  domain/         nutrition, diary, recipes, shopping, profile (pure Dart rules)
  data/           JSON mappers, repositories, preferences, seed data
  presentation/   cubits, pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`. *Nutrients* means
`protein, carbs, fat, fiber, sugar` in grams and `sodium` in milligrams.

| Collection | Fields |
|---|---|
| `/foods` | `id, name, category, serving, custom, favorite`, nutrients per 100 g |
| `/entries` | `id, name, meal, date, grams, foodId, recipeId`, nutrients of the portion |
| `/recipes` | `id, name, servings, minutes, color, steps[], ingredients[{foodId, name, grams, nutrients per 100 g}]` |
| `/meals` | `id, name, items[entry]` |
| `/targets` | `id (yyyy-MM-dd), from, protein, carbs, fat` |
| `/workouts` | `id, name, minutes, calories, date` |
| `/weighins` | `id (yyyy-MM-dd), date, kg` |
| `/shopping` | `id, name, grams, done, manual` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Covers calories, label checks, recipe scaling, targets over time, exercise budget, the shopping list and the calculator, plus every screen on two phone sizes.

## Limitations

- Food values are approximate sample data. Calories are derived from macros (4/4/9 kcal per gram).
- The bundled backend is a simulation stored on the device; nothing syncs until you connect a server.
- There is no barcode scanner, photo recognition or health-platform sync.
- Targets are general estimates, not medical advice.
