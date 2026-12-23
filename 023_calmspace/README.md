# Calmspace

Meditation that starts from how you feel, and learns what actually helps you.

## Features

**Today**
- Pick a feeling and get suggestions based on time of day, your usual length and what lifted you before
- Mood check-ins with feelings and a note, daily goal and streak
- Continue where you left off in a course

**Explore**
- 18 sessions by 4 guides; search, filter by theme and length, sort, favorites
- Session pages with a step-by-step outline, your history and related practices
- Three courses where each lesson opens the day after the one before

**Practice**
- Full-screen player with timed prompts, seeking, pause and early finish
- Breathing guide with four rhythms, plus your own with custom phases
- Silent timers with interval pulses
- The clock stays correct when the app goes to the background

**Reflect**
- Mood after each practice and a line for your journal
- Journal with daily questions, search and editing
- Mood chart, common feelings and a ranking of what helps you

**Journey**
- Weekly minutes, a ten-week practice garden, streaks with a forgiven day, milestones
- Letters: weekly recaps, open lessons and passed marks

**Account and settings**
- Sign in, sign up, profile, data export, light and dark mode
- Goal, usual length, forgiven days, countdown and vibration

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_mood.png" alt="Onboarding mood" width="200"><br><sub>Onboarding mood</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_today.png" alt="Today" width="200"><br><sub>Today</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_check_in.png" alt="Check in" width="200"><br><sub>Check in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_explore_filtered.png" alt="Explore filtered" width="200"><br><sub>Explore filtered</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_session.png" alt="Session" width="200"><br><sub>Session</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_player.png" alt="Player" width="200"><br><sub>Player</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_reflection.png" alt="Reflection" width="200"><br><sub>Reflection</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_guide.png" alt="Guide" width="200"><br><sub>Guide</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_course.png" alt="Course" width="200"><br><sub>Course</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_breathe.png" alt="Breathe" width="200"><br><sub>Breathe</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_new_rhythm.png" alt="New rhythm" width="200"><br><sub>New rhythm</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_silent_timers.png" alt="Silent timers" width="200"><br><sub>Silent timers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_journey.png" alt="Journey" width="200"><br><sub>Journey</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_mood.png" alt="Mood" width="200"><br><sub>Mood</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_journal_entry.png" alt="Journal entry" width="200"><br><sub>Journal entry</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_milestones.png" alt="Milestones" width="200"><br><sub>Milestones</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_letters.png" alt="Letters" width="200"><br><sub>Letters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  domain/         sessions, breathing, practice, courses, wellbeing, letters (pure Dart rules)
  data/           JSON mappers, repositories, preferences, seed data
  presentation/   cubits, pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

Each collection supports `GET`, `POST`, `PUT /:id` and `DELETE /:id`.

| Collection | Fields |
|---|---|
| `/meditations` | `id, title, guide, minutes, moods[], topic, color, steps[], summary, favorite` |
| `/guides` | `id, name, style, bio, color` |
| `/courses` | `id, title, summary, guide, color, lessons[{title, minutes, steps[]}]` |
| `/sittings` | `id, title, date, minutes, meditationId, courseId, lesson, before, after` |
| `/checkins` | `id, date, level (1-5), feelings[], note` |
| `/journal` | `id, date, prompt, text, sittingId` |
| `/patterns` | `id, label, benefit, seconds[4]` |
| `/timers` | `id, name, minutes, interval` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Covers breathing phases, streaks with grace, lesson unlocking, suggestions, filters and the practice clock, plus every screen on two phone sizes.

## Limitations

- Sessions are silent. Guidance is shown as timed text; there is no audio.
- The bundled backend is a simulation stored on the device; nothing syncs until you connect a server.
- Letters appear inside the app only. No system notifications are sent.
- The app supports wellbeing and is not a medical product.
