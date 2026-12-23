# StarChart

A pocket planetarium and observing log: what is up tonight, when to look, and what you have already seen.

## Features

**Tonight**
- Sunset, true darkness and sunrise for your site, drawn as a night timeline
- Moon phase with rise and set times, and advice on what it leaves visible
- Planets and deep-sky picks with their best time, height and direction

**Sky map**
- The whole sky for any minute of the night, with stars, planets, Moon and Milky Way
- Drag through time, pinch to zoom, tap an object to identify it
- Lines and names can be switched off

**Explore**
- 7 planets, 24 constellations, 18 deep-sky objects and about 150 named stars
- Search, "up tonight" and "not seen yet" filters, three sort orders
- Altitude curve through the night for every object
- Orbits you can move through time, planets compared at true scale, your weight and age elsewhere

**Events**
- Meteor showers with an expected rate for your own sky, eclipses to 2030
- Moon phases, equinoxes, solstices and oppositions, calculated on the device

**Observing**
- A plan that sorts your targets by the best time to see them
- A log with rating, instrument, place and notes; logging ticks the plan
- Several observing sites with coordinates, clock offset and sky darkness
- Red light mode that protects night vision

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_tonight.png" alt="Tonight" width="200"><br><sub>Tonight</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sky_map.png" alt="Sky map" width="200"><br><sub>Sky map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sky_map_selected.png" alt="Sky map selected" width="200"><br><sub>Sky map selected</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_explore_planets.png" alt="Explore planets" width="200"><br><sub>Explore planets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_explore_deep_sky.png" alt="Explore deep sky" width="200"><br><sub>Explore deep sky</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_planet.png" alt="Planet" width="200"><br><sub>Planet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_planet_you.png" alt="Planet you" width="200"><br><sub>Planet you</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_orbits.png" alt="Orbits" width="200"><br><sub>Orbits</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_compare.png" alt="Compare" width="200"><br><sub>Compare</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_constellation.png" alt="Constellation" width="200"><br><sub>Constellation</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_galaxy.png" alt="Galaxy" width="200"><br><sub>Galaxy</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_star.png" alt="Star" width="200"><br><sub>Star</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_moon.png" alt="Moon" width="200"><br><sub>Moon</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_events.png" alt="Events" width="200"><br><sub>Events</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_meteor_shower.png" alt="Meteor shower" width="200"><br><sub>Meteor shower</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_log.png" alt="Log" width="200"><br><sub>Log</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_log_sighting.png" alt="Log sighting" width="200"><br><sub>Log sighting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_sites.png" alt="Sites" width="200"><br><sub>Sites</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_new_site.png" alt="New site" width="200"><br><sub>New site</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_red_light.png" alt="Red light" width="200"><br><sub>Red light</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_tonight_light.png" alt="Tonight light" width="200"><br><sub>Tonight light</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account and no location permission are needed. Lisbon is the first site; add your own under the
place name on the Tonight tab.

## Architecture

```
lib/
  core/          REST client, mock server, theme, widgets, charts
  domain/        positions, nights, events, catalogue objects
  data/          JSON mappers, repositories and the seed catalogue
  presentation/  cubits, pages, painters and shared widgets
```

`domain/astronomy.dart` holds the position formulas and `domain/night.dart` turns them into rise,
best and set times. Both are plain Dart, tested against published events. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/planets` | id, name, tagline, color, bandColor, hasRings, isBanded, gravity, distanceAu, diameterKm, dayHours, yearDays, moons, temperature, tilt, escapeVelocity, facts[], howToSee |
| `/constellations` | id, name, meaning, season, story, tip, stars[name, constellation, ra, dec, magnitude, color, lightYears], lines[[from, to]] |
| `/deep-sky` | id, name, catalogue, type, constellation, ra, dec, magnitude, distance, instrument, description |
| `/showers` | id, name, peakMonth, peakDay, rate, parent, ra, dec, note |
| `/eclipses` | id, date, isSolar, type, region |
| `/sites` | id, name, latitude, longitude, utcOffsetMinutes, darkness |
| `/observations` | id, targetId, at, siteName, instrument, rating, notes |
| `/plan` | id (target id), addedAt |

Right ascension and declination are in degrees, epoch J2000. Planet ids must be the English
lower-case names, because the orbit formulas are looked up by id.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- Planet positions use approximate orbits, valid from 1800 to 2050 and good to a few arc minutes. The
  Moon is good to about a third of a degree, and rise and set times to a few minutes.
- Times use the clock offset you set for a site. Daylight saving is not applied automatically.
- The map does not follow the compass or motion sensors of the phone.
- The Moon is always drawn as seen from the northern hemisphere.
- Meteor rates are estimates from height, moonlight and sky darkness.
- Moon counts are as of 2025. Pictures are drawn, not photographs.
- The backend is simulated on the device.
