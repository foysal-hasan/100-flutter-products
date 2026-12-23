# LingoLeap

A Spanish course that fits in a coffee break: short lessons, spaced reviews and a frog called Lupo.

## Features

**Learn**
- Five units, 20 lessons and 100 words, each with article, example sentence and usage note
- Five exercise types: multiple choice, gap fill, word bank, typing and pair matching
- Typed answers forgive missing accents and single typos, or count them with strict accents on
- Missed exercises come back before the lesson ends
- A grammar guide for every unit with example tables
- Checkpoints that let confident learners skip a unit with at most three mistakes

**Remember**
- Spaced repetition over 1, 3, 7, 16 and 35 days; cramming does not advance a word
- Reviews of due words, weak words, recent mistakes or starred words
- Word list with accent-insensitive search, five filters and four sort orders
- Word pages with memory strength, next review date, mistakes and a personal note
- Five dialogues with tap-to-translate lines and comprehension questions

**Stay motivated**
- Hearts that refill every 30 minutes, or right after a practice session
- Streak calendar with streak freezes that cover missed days automatically
- Three rotating daily quests, six medals with four levels, and gems to spend in the shop
- Weekly league with promotion and demotion zones
- Inbox built from real events: due words, open streaks, unclaimed rewards, league position
- Session history with every mistake and a one-tap repeat

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_memory.png" alt="Onboarding memory" width="200"><br><sub>Onboarding memory</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_learn.png" alt="Learn" width="200"><br><sub>Learn</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_lesson_preview.png" alt="Lesson preview" width="200"><br><sub>Lesson preview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_exercise_choice.png" alt="Exercise choice" width="200"><br><sub>Exercise choice</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_exercise_match.png" alt="Exercise match" width="200"><br><sub>Exercise match</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_exercise_word_bank.png" alt="Exercise word bank" width="200"><br><sub>Exercise word bank</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_unit_guide.png" alt="Unit guide" width="200"><br><sub>Unit guide</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_daily_quests.png" alt="Daily quests" width="200"><br><sub>Daily quests</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_practise.png" alt="Practise" width="200"><br><sub>Practise</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_story.png" alt="Story" width="200"><br><sub>Story</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_session_summary.png" alt="Session summary" width="200"><br><sub>Session summary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_words.png" alt="Words" width="200"><br><sub>Words</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_word_detail.png" alt="Word detail" width="200"><br><sub>Word detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_league.png" alt="League" width="200"><br><sub>League</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_medals.png" alt="Medals" width="200"><br><sub>Medals</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_history.png" alt="History" width="200"><br><sub>History</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_session_detail.png" alt="Session detail" width="200"><br><sub>Session detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_streak.png" alt="Streak" width="200"><br><sub>Streak</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_shop.png" alt="Shop" width="200"><br><sub>Shop</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_learn_dark.png" alt="Learn dark" width="200"><br><sub>Learn dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (already filled in).

## Architecture

```
lib/
  app.dart                 composition root: brand, providers, tabs
  domain/                  exercises, grading, memory, streaks, league, rewards
  data/                    JSON mappers, course content, mock seed
  presentation/
    cubits/                learner, session, preferences, result recording
    pages/                 one file per screen
    widgets/               mascot, chunky buttons, exercise views, tiles
  core/                    REST client, mock server, theme, shared widgets
```

Rules such as grading, scheduling and streaks are plain Dart in `domain/` and are unit tested.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Access | Fields |
|---|---|---|
| `/units` | read | `id, number, title, goal, tips[{title, body, examples[{es, en}]}]` |
| `/lessons` | read | `id, unitId, title, icon` |
| `/words` | read | `id, lessonId, es, en, article, example, exampleEn, note` |
| `/stories` | read | `id, unitId, title, summary, icon, lines[{speaker, es, en}], questions[{prompt, options, answer}]` |
| `/rivals` | read | `id, name, learning, streak, dailyXp[7]` |
| `/learners` | read, write | `id, hearts, heartsUpdatedAt, gems, freezes, boosts, completed, stories, xpByDay, frozenDays, claimed, readNotices` |
| `/memories` | read, write | `id` (word id)`, stage, dueAt, seen, correct, starred, note` |
| `/sessions` | read, write | `id, kind, refId, title, at, xp, correct, total, seconds, mistakes[{prompt, response, answer, wordId}]` |

Collections are scoped to the bearer token's user. Sign-in uses `/auth/login`, `/auth/register`,
`/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Data lives in an in-app mock backend on the device; there is no sync.
- League rivals are sample data and the league does not roll over to a new group on Monday.
- There is no audio, so listening and speaking are not trained.
- Reminders appear in the in-app inbox only, not as system notifications.
