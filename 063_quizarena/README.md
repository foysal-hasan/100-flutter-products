# QuizArena

Fast trivia with duels, a daily challenge and quizzes you write yourself.

## Features

**Play**
- 90 questions in six categories and three difficulties, each with an explanation
- Quick games, survival with three lives and a shrinking clock, and practice of past mistakes
- A daily challenge with the same seven questions for everyone, one attempt and a calendar
- Points for speed, difficulty and streaks; 50:50, extra time and skip as lifelines

**Duels**
- Challenge any player to five questions; both sides have 48 hours
- Statuses for your turn, waiting, won, lost, draw and expired
- Question-by-question comparison, head-to-head record and rematch
- Leaving a duel or the daily challenge ends the attempt, so nobody can peek

**Studio**
- Write quizzes with four answers, difficulty and explanation; reorder, edit and keep drafts
- Share a quiz as a text code that works offline, and import codes from others
- Results per quiz

**Progress**
- Levels overall and per category, accuracy, history with a trend and full answer review
- Weekly and all-time ranks with a podium, friends filter and player profiles
- Six medals with three levels, coins and a lifeline shop
- Saved questions and an inbox for turns, results and expiring duels

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_duels.png" alt="Onboarding duels" width="200"><br><sub>Onboarding duels</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_arena.png" alt="Arena" width="200"><br><sub>Arena</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_question.png" alt="Question" width="200"><br><sub>Question</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_answer.png" alt="Answer" width="200"><br><sub>Answer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_result.png" alt="Result" width="200"><br><sub>Result</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_survival.png" alt="Survival" width="200"><br><sub>Survival</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_category.png" alt="Category" width="200"><br><sub>Category</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_daily_calendar.png" alt="Daily calendar" width="200"><br><sub>Daily calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_duels.png" alt="Duels" width="200"><br><sub>Duels</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_duel_your_turn.png" alt="Duel your turn" width="200"><br><sub>Duel your turn</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_duel_result.png" alt="Duel result" width="200"><br><sub>Duel result</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_new_duel.png" alt="New duel" width="200"><br><sub>New duel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_ranks.png" alt="Ranks" width="200"><br><sub>Ranks</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_player.png" alt="Player" width="200"><br><sub>Player</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_studio.png" alt="Studio" width="200"><br><sub>Studio</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_quiz_detail.png" alt="Quiz detail" width="200"><br><sub>Quiz detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_quiz_editor.png" alt="Quiz editor" width="200"><br><sub>Quiz editor</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_question_editor.png" alt="Question editor" width="200"><br><sub>Question editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_medals.png" alt="Medals" width="200"><br><sub>Medals</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_history.png" alt="History" width="200"><br><sub>History</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_saved_questions.png" alt="Saved questions" width="200"><br><sub>Saved questions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_shop.png" alt="Shop" width="200"><br><sub>Shop</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_arena_light.png" alt="Arena light" width="200"><br><sub>Arena light</sub></td></tr>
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
  domain/                  scoring, daily selection, duels, ranking, quiz codes, medals
  data/                    JSON mappers, question bank, mock seed
  presentation/
    cubits/                game clock and answers, wallet, preferences, recording
    pages/                 one file per screen
    widgets/               spotlight panels, answer tiles, countdown, tiles
  core/                    REST client, mock server, theme, shared widgets
```

Game rules are plain Dart in `domain/` with unit tests.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Access | Fields |
|---|---|---|
| `/questions` | read | `id, category, difficulty, text, options[4], answer, explanation` |
| `/quizzes` | read, write | `id, title, description, category, author, createdAt, questions[]` |
| `/games` | read, write | `id, mode, label, category?, refId, playedAt, seconds, answers[{questionId, picked?, isCorrect, points}]` |
| `/duels` | read, write | `id, opponentId, category?, questionIds[], createdAt, myPoints[], theirPoints[], repliesAt, startedByMe` |
| `/rivals` | read, write | `id, name, motto, skill, favourite, earlierPoints, weekPoints[7], isFriend` |
| `/players` | read, write | `id, coins, lifelines, savedIds[], claimed[], readNotices[]` |

Collections are scoped to the bearer token's user. Sign-in uses `/auth/login`, `/auth/register`,
`/auth/forgot` and `/auth/me`. For ranked play the server should check answers and hold back
`theirPoints` until both players are done.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Opponents are simulated on the device: their answers follow a skill value, not a real person.
- Rival points are sample data. Only your own points change.
- Closing the app in the middle of a duel does not record a forfeit.
- Quiz codes grow with the quiz. Long quizzes give long codes.
- Reminders appear in the in-app inbox only, not as system notifications.
