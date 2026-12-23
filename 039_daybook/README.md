# Daybook

A private diary that feels like paper and remembers like a friend.

## Features

**Write**
- Entries with date, mood, tags, place and journal
- Light formatting: headings, bold, italic, quotes and lists
- Drafts are kept while you type; leaving a changed entry asks first
- Daily word goal shown above the keyboard
- A daily prompt you can skip, a prompt library by topic, your own prompts, and all your answers to one question in one place

**Look back**
- On this day: what you wrote on the same date in earlier years, leap days included
- Letters to your future self, sealed until the day you choose
- A random page, and any journal read page by page as a book

**See patterns**
- Month calendar and a whole year coloured by mood
- Streaks, words per month, mood per weekday and which tags go with good days
- Ten milestones with progress
- The words you use most, linked to the entries that contain them

**Organise and protect**
- Several journals with their own covers
- Search by text, journal, mood, tags and bookmarks
- Four-digit passcode that locks when the app is hidden and pauses after five wrong attempts
- Hide entry text in lists, export any journal or year as Markdown
- Preferences: daily goal, reading size, week start

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_moods.png" alt="Onboarding moods" width="200"><br><sub>Onboarding moods</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_entry.png" alt="Entry" width="200"><br><sub>Entry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_write_entry.png" alt="Write entry" width="200"><br><sub>Write entry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_year_in_moods.png" alt="Year in moods" width="200"><br><sub>Year in moods</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_look_back.png" alt="Look back" width="200"><br><sub>Look back</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_letters.png" alt="Letters" width="200"><br><sub>Letters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_letter.png" alt="Letter" width="200"><br><sub>Letter</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_write_letter.png" alt="Write letter" width="200"><br><sub>Write letter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_mood_patterns.png" alt="Mood patterns" width="200"><br><sub>Mood patterns</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_milestones.png" alt="Milestones" width="200"><br><sub>Milestones</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_prompts.png" alt="Prompts" width="200"><br><sub>Prompts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_prompt.png" alt="Prompt" width="200"><br><sub>Prompt</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_journals.png" alt="Journals" width="200"><br><sub>Journals</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_reader.png" alt="Reader" width="200"><br><sub>Reader</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_book_cover.png" alt="Book cover" width="200"><br><sub>Book cover</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_export.png" alt="Export" width="200"><br><sub>Export</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_passcode.png" alt="Passcode" width="200"><br><sub>Passcode</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_locked.png" alt="Locked" width="200"><br><sub>Locked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_journal_dark.png" alt="Journal dark" width="200"><br><sub>Journal dark</sub></td></tr>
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
  core/            REST client, mock server, account, theme, shared widgets
  domain/          entries, search, markup, statistics, prompts, letters
  data/            JSON mapping, repositories, draft and passcode storage, seed
  presentation/    cubits, pages and widgets
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/entries` | `id`, `date`, `title`, `body` (light markup), `prompt`, `journalId`, `mood` (`awful` to `great`), `tags`, `place`, `favourite` |
| `/journals` | `id`, `name`, `color` (ARGB integer) |
| `/letters` | `id`, `title`, `body`, `writtenAt`, `opensOn`, `openedAt` |
| `/prompts` | `id`, `text` |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover streaks, leap days, mood patterns, markup, search, letters and the passcode pause.

## Limitations

- Data lives in an on-device mock backend and is not encrypted. The passcode is a privacy screen.
- The passcode is kept in local preferences; there is no biometric unlock.
- Sealed letters are hidden by the app, but a real backend should also withhold their text.
- Entries hold text only. Photos and audio are not supported.
