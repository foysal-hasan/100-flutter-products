# Simmer

A cookbook that follows you from "what's for dinner?" to a full shopping bag, a calm kitchen and a journal of what worked.

## Features

**Recipes**
- 18 recipes with illustrated covers, tags, difficulty and time; search by title, ingredient or tag
- Filters for time, diet, saved and self-written, sorted by name, speed or how often you cook them
- Write your own with ingredients, units, aisles and step timers. Editing a built-in recipe saves your version
- Quantities scale to any number of servings, in metric or US units, with kitchen fractions
- Private notes, cookbooks (collections) and cooking history on every recipe

**Cooking**
- Cook mode: one large step at a time with the quantities that step needs
- Several timers at once; they keep running across steps and screens
- Finish with a rating and a note, saved to the journal

**Planning and shopping**
- Weekly plan with breakfast, lunch and dinner; move, resize, mark as cooked, repeat last week
- Shopping list built from a recipe or a whole week. Equal ingredients merge across units (500 ml + 1 l)
- Grouped by aisle, swipe to delete with undo, clear what is bought
- Staples are always at home, so they never reach the list
- "Use what I have" ranks recipes by what is missing

**Journal**
- Weekly goal, streak, cooks per week and most repeated dishes

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_plan.png" alt="Onboarding plan" width="200"><br><sub>Onboarding plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_today.png" alt="Today" width="200"><br><sub>Today</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_recipes.png" alt="Recipes" width="200"><br><sub>Recipes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_recipe_filters.png" alt="Recipe filters" width="200"><br><sub>Recipe filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_recipe.png" alt="Recipe" width="200"><br><sub>Recipe</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_recipe_method.png" alt="Recipe method" width="200"><br><sub>Recipe method</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_plan_sheet.png" alt="Plan sheet" width="200"><br><sub>Plan sheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_cook_mode.png" alt="Cook mode" width="200"><br><sub>Cook mode</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_finish.png" alt="Finish" width="200"><br><sub>Finish</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_pick_recipe.png" alt="Pick recipe" width="200"><br><sub>Pick recipe</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_shopping.png" alt="Shopping" width="200"><br><sub>Shopping</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_add_item.png" alt="Add item" width="200"><br><sub>Add item</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_kitchen.png" alt="Kitchen" width="200"><br><sub>Kitchen</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_use_what_i_have.png" alt="Use what i have" width="200"><br><sub>Use what i have</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_cookbooks.png" alt="Cookbooks" width="200"><br><sub>Cookbooks</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_cookbook.png" alt="Cookbook" width="200"><br><sub>Cookbook</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_recipe_form.png" alt="Recipe form" width="200"><br><sub>Recipe form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_staples.png" alt="Staples" width="200"><br><sub>Staples</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. New accounts can be created too.

## Architecture

```
lib/
  core/           REST client, mock server, theme, shared widgets
  domain/         measures, recipes, filters, plan, shopping merge, kitchen match, timers, journal stats
  data/           JSON mappers, repositories and seed data
  presentation/
    cubits/       preferences and running timers
    pages/        one file per screen
    widgets/      rows, sheets, painters
```

Rules live in `domain/` as pure Dart. `Clock.now` is the single source of time, so tests can pin it.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/recipes` | id, title, summary, category, minutes, servings, difficulty, color, art, tags[], favourite, isMine, notes, ingredients[] (name, amount, unit, aisle), steps[] (text, minutes) |
| `/meals` | id, date, slot (breakfast, lunch, dinner), recipeId, servings, cooked |
| `/shopping` | id, name, amount, unit, aisle, checked, recipes[] |
| `/journal` | id, recipeId, title, cookedAt, servings, rating, note |
| `/cookbooks` | id, name, color, recipeIds[] |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`test/domain_test.dart` covers unit conversion, list merging, week boundaries, streaks and timers. The screenshot
tour opens every screen at 390x844 and 360x640 and fails on overflow.

## Limitations

- Timers show as finished in the app. There is no sound or system notification yet.
- Recipe covers are illustrations chosen from a set; photos cannot be uploaded.
- Weight and volume are never converted into each other, because that depends on the ingredient.
- Preferences, staples and running timers stay on the device and do not sync. Timers end when the app closes.
