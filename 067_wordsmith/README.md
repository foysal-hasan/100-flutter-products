# Wordsmith

A literary vocabulary trainer: one good word a day, and a review schedule that makes it stick.

## Features

**Dictionary**
- 48 entries with pronunciation, level, example, synonyms, opposites and origin
- Search by word, synonym or meaning; filter by part of speech, level and progress
- Synonyms and opposites that have an entry are links
- Add, edit and delete your own entries, with duplicate and example checks

**Word roots**
- 15 Latin and Greek roots, each with its word family and a family quiz

**Spaced repetition**
- Flashcards rated Again, Hard, Good or Easy, with the next interval shown on each button
- Forgotten cards return in the same session; the last rating can be undone
- A daily limit for new words, and a forecast of upcoming reviews

**Quizzes**
- Meanings, synonyms, fill the gap and spelling, over the dictionary, a list or tricky words
- Missed words go back into today's review
- Result history with a trend line and a retry for missed words

**Writing and lists**
- A daily prompt to use the word of the day; the notebook checks that you used it
- Lists with descriptions, drag to reorder, sorting, swipe to remove and undo

**Progress**
- Practice heatmap, streaks, recall rate and strength of every word

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_archive.png" alt="Archive" width="200"><br><sub>Archive</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_dictionary.png" alt="Dictionary" width="200"><br><sub>Dictionary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_entry.png" alt="Entry" width="200"><br><sub>Entry</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_new_entry.png" alt="New entry" width="200"><br><sub>New entry</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_roots.png" alt="Roots" width="200"><br><sub>Roots</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_root.png" alt="Root" width="200"><br><sub>Root</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_practice.png" alt="Practice" width="200"><br><sub>Practice</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_flashcard.png" alt="Flashcard" width="200"><br><sub>Flashcard</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_quiz_setup.png" alt="Quiz setup" width="200"><br><sub>Quiz setup</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_quiz_answer.png" alt="Quiz answer" width="200"><br><sub>Quiz answer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_quiz_history.png" alt="Quiz history" width="200"><br><sub>Quiz history</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_lists.png" alt="Lists" width="200"><br><sub>Lists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_list.png" alt="List" width="200"><br><sub>List</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_notebook.png" alt="Notebook" width="200"><br><sub>Notebook</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_progress.png" alt="Progress" width="200"><br><sub>Progress</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  core/          REST client, mock server, account, theme, widgets, charts
  domain/        words, spaced repetition, quizzes, progress
  data/          JSON mappers, repositories and the seed dictionary
  presentation/  cubits, pages and shared widgets
```

The review schedule lives in `domain/review.dart` as pure functions. `StudyRecorder` is the only
place that writes answers. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/words` | id, term, phonetic, partOfSpeech, level, definition, example, origin, synonyms[], antonyms[], rootIds[], isCustom |
| `/roots` | id, form, language, meaning, note |
| `/lists` | id, name, description, wordIds[] |
| `/reviews` | id (word id), due, firstSeen, intervalDays, ease, streak, lapses |
| `/days` | id (yyyy-MM-dd), answers, correct |
| `/sentences` | id, wordId, text, at |
| `/quizzes` | id, at, mode, source, total, missedIds[] |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Accounts use `/auth/login`,
`/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- The backend is simulated on the device; accounts are for demonstration only.
- Pronunciation is written, not spoken. There is no audio.
- The notebook checks that a sentence contains the word, not that it is used correctly.
- Levels are editorial estimates, not official CEFR ratings.
