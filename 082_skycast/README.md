# SkyCast

Weather that answers the question: when does the rain start, when should I run, and what do I pack?

## Features

**Forecast**
- Animated sky that follows the current weather and time of day in each place
- Plain-language summary ("Rain from 14:00"), feels-like temperature and a 24-hour strip
- Ten-day outlook, plus a page per day with charts for temperature, rain, wind, humidity and UV
- Sunrise, sunset, day length and moon phase calculated from date and coordinates
- Air quality index with four pollutants against guideline values, and pollen

**Warnings and watches**
- Warnings for storms, heat, frost, wind, heavy rain, snow, UV and air across all saved places
- Each warning lists its time span, peak value and what to do
- Watches such as "Feels like below -10° in Oslo" with a live preview of the next match

**Planning**
- Activities with your own limits for temperature, wind, rain, light and length
- The best window for each day, scored by its worst hour
- Trips with the forecast for their dates and a packing list built from it, plus your own items

**Places**
- 18 cities in their own time zones: search, reorder, swipe to remove with undo
- Side-by-side comparison of two places

**Settings**: °C or °F, km/h, mph or m/s, mm or inches, 24 or 12-hour clock, warning range, theme.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_planner.png" alt="Onboarding planner" width="200"><br><sub>Onboarding planner</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_today.png" alt="Today" width="200"><br><sub>Today</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today_details.png" alt="Today details" width="200"><br><sub>Today details</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_ten_days.png" alt="Ten days" width="200"><br><sub>Ten days</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_day.png" alt="Day" width="200"><br><sub>Day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_air_quality.png" alt="Air quality" width="200"><br><sub>Air quality</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_warnings.png" alt="Warnings" width="200"><br><sub>Warnings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_warning.png" alt="Warning" width="200"><br><sub>Warning</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_watches.png" alt="Watches" width="200"><br><sub>Watches</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_edit_watch.png" alt="Edit watch" width="200"><br><sub>Edit watch</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_new_activity.png" alt="New activity" width="200"><br><sub>New activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_trip.png" alt="Trip" width="200"><br><sub>Trip</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_new_trip.png" alt="New trip" width="200"><br><sub>New trip</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_places.png" alt="Places" width="200"><br><sub>Places</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_add_place.png" alt="Add place" width="200"><br><sub>Add place</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_compare.png" alt="Compare" width="200"><br><sub>Compare</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_ten_days_dark.png" alt="Ten days dark" width="200"><br><sub>Ten days dark</sub></td></tr>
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
  app.dart          composition root: brand, providers, tabs
  domain/           weather, units, astronomy, air, alerts, activity, trip rules
  data/             JSON mappers, mock seed, forecast generator
  presentation/
    cubits/         units, selected place and warning preferences
    pages/          one file per screen
    widgets/        animated sky, hourly strip, sun arc, gauges
  core/             REST client, mock server, design system
```

Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/cities` | id, name, country, latitude, longitude, offsetMinutes, isSaved, position |
| `/forecasts` (read only, id is the city id) | id, hours[time, celsius, sky, rainChance, rainMm, windKmh, humidity, uv, pressure, visibilityKm], air[pm25, pm10, ozone, nitrogen, pollen] |
| `/rules` | id, cityId, metric, isAbove, threshold, isPaused |
| `/activities` | id, name, icon, minCelsius, maxCelsius, maxWindKmh, maxRainChance, hours, light |
| `/trips` | id, name, cityId, start, end, packed, extras |

Hour times are local to the city, without a zone suffix.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Forecasts are generated sample data, not live weather. Do not use the warnings for safety decisions.
- Watches are evaluated inside the app; no push notifications are sent.
- Cities use a fixed UTC offset, so daylight-saving changes are not applied.
- Sunrise and sunset are accurate to a few minutes.
