# RadioDial

Turn an analogue dial through stations from around the world, record what you would miss, and wake up to it.

## Features

**Tune in**
- Draggable FM dial with station lock, seek, signal meter and static between stations
- Dotted world map with day and night, local time per city and its stations
- Search by name, city, genre or frequency; filter by genre; three sort orders
- Eight presets that you can reorder

**Programmes**
- Weekly schedules per station and a guide of what is on now and later
- Follow a show to see it in the inbox before it starts
- "What was that song?" log per station, and a saved-songs list

**Recordings**
- Record an episode from any schedule, or set your own station, date and length
- One-tuner rule: overlapping recordings are refused with the reason
- Storage limit with reserved space; playback with position memory, skip and speed

**Bedside**
- Sleep timer with fade-out and "10 more minutes"
- Alarms by weekday or once, with snooze and rising volume

**Yours**
- Listening time by day, station and genre, with estimated data use
- Add, edit and delete your own stations; the form checks for free dial space

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_map.png" alt="Onboarding map" width="200"><br><sub>Onboarding map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_onboarding_bedside.png" alt="Onboarding bedside" width="200"><br><sub>Onboarding bedside</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_tuner.png" alt="Tuner" width="200"><br><sub>Tuner</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_tuner_static.png" alt="Tuner static" width="200"><br><sub>Tuner static</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_explore_map.png" alt="Explore map" width="200"><br><sub>Explore map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_explore_search.png" alt="Explore search" width="200"><br><sub>Explore search</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_station.png" alt="Station" width="200"><br><sub>Station</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_programme.png" alt="Programme" width="200"><br><sub>Programme</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_guide.png" alt="Guide" width="200"><br><sub>Guide</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_library.png" alt="Library" width="200"><br><sub>Library</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_presets.png" alt="Presets" width="200"><br><sub>Presets</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_recordings.png" alt="Recordings" width="200"><br><sub>Recordings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_recording_player.png" alt="Recording player" width="200"><br><sub>Recording player</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_recording_form.png" alt="Recording form" width="200"><br><sub>Recording form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_saved_songs.png" alt="Saved songs" width="200"><br><sub>Saved songs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_listening.png" alt="Listening" width="200"><br><sub>Listening</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_station_form.png" alt="Station form" width="200"><br><sub>Station form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_bedside.png" alt="Bedside" width="200"><br><sub>Bedside</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_alarm_form.png" alt="Alarm form" width="200"><br><sub>Alarm form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_alarm_ringing.png" alt="Alarm ringing" width="200"><br><sub>Alarm ringing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_tuner_light.png" alt="Tuner light" width="200"><br><sub>Tuner light</sub></td></tr>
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
  app.dart          brand and collections
  domain/           dial, programmes, recordings, alarms, listening stats, alerts
  data/             JSON mappers and seed data
  presentation/     cubits (tuner, preferences), pages, widgets
  core/             REST client, mock server, theme, shared widgets
```

`Airwaves` joins the collections into one read-only view that screens query.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/stations` | id, name, city, genre, frequency, color, tagline, streamUrl, presetSlot, isCustom |
| `/cities` | id (name), country, latitude, longitude, utcOffsetMinutes |
| `/programs` | id, stationId, title, host, description, days (1 to 7), startMinute, durationMinutes |
| `/tracks` | id, title, artist, genre |
| `/follows` | id (programme id) |
| `/songs` | id (track id), title, artist, genre, stationId, savedAt |
| `/recordings` | id, stationId, programId, title, startsAt, durationMinutes, kbps, positionSeconds |
| `/sessions` | id, stationId, startedAt, seconds |
| `/alarms` | id, minute, days, stationId, label, isOn, fadeSeconds |

Each collection answers `GET`, `POST`, `PUT /:id` and `DELETE /:id`. To play real audio, drive a
player from `TunerCubit`, which holds the frequency, play state and volume.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command regenerates `screenshots/`.

## Limitations

- Audio is simulated. No stream is opened, and recordings hold no sound.
- Alarms ring only while the app is open; there are no system notifications.
- Stations, shows and songs are fictional. Song logs are generated from the clock.
- City times use fixed offsets and ignore daylight saving. Schedules use your local time.
- Listening time is saved when you stop or change station.
