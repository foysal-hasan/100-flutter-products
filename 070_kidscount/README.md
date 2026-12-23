# KidsCount

First maths for children from 3 to 7: gentle games, a map to explore, and a clear report for parents.

## Features

**Games**
- Ten skills: counting, shapes, writing numerals, comparing, matching pairs, number order, patterns,
  adding, taking away and partners of ten
- Writing follows the finger along each stroke in the right order and direction
- A wrong answer is ruled out instead of ending the task, and the right one is pointed out after a
  few tries, so every task ends well

**Map and practice**
- 24 levels in four worlds that open one after the other, with up to three stars each
- Free practice of any skill at the level the child has reached

**Stickers**
- Stars buy stickers; children drag, resize and store them on their own picture

**Children**
- Several children on one device, each with a buddy, progress, stars and stickers

**For parents, behind a multiplication gate**
- Play time of the week and a daily limit with a friendly break screen
- Mastery of every skill, tasks that needed a second try, and ideas for offline play
- Full game history; tasks per game, help and calm mode can be set
- No ads, no purchases, no links

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_who_is_playing.png" alt="Who is playing" width="200"><br><sub>Who is playing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_map.png" alt="Map" width="200"><br><sub>Map</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_games.png" alt="Games" width="200"><br><sub>Games</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_counting.png" alt="Counting" width="200"><br><sub>Counting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_writing.png" alt="Writing" width="200"><br><sub>Writing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_comparing.png" alt="Comparing" width="200"><br><sub>Comparing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_adding.png" alt="Adding" width="200"><br><sub>Adding</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_patterns.png" alt="Patterns" width="200"><br><sub>Patterns</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_pairs.png" alt="Pairs" width="200"><br><sub>Pairs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_result.png" alt="Result" width="200"><br><sub>Result</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_stickers.png" alt="Stickers" width="200"><br><sub>Stickers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_sticker_shop.png" alt="Sticker shop" width="200"><br><sub>Sticker shop</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_parental_gate.png" alt="Parental gate" width="200"><br><sub>Parental gate</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_parents.png" alt="Parents" width="200"><br><sub>Parents</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_skill_report.png" alt="Skill report" width="200"><br><sub>Skill report</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_edit_child.png" alt="Edit child" width="200"><br><sub>Edit child</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_break_time.png" alt="Break time" width="200"><br><sub>Break time</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_games_dark.png" alt="Games dark" width="200"><br><sub>Games dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account is needed. Two sample children are included. The parents' area opens with the lock button
after a multiplication task.

## Architecture

```
lib/
  core/          REST client, mock server, theme, widgets, charts
  domain/        questions, tracing, pairs, levels, mastery, time limit, gate
  data/          JSON mappers, repositories and seed data
  presentation/  cubits, pages, game boards and painters
```

Question generators, numeral strokes and the pairs game are plain Dart in `domain/`, tested with many
random seeds. Animals, shapes and worlds are painted in code. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/players` | id, name, animal, age |
| `/levels` | id, number, world, skill, max, variant |
| `/sessions` | id, playerId, levelId (null for practice), skill, correct, total, seconds, playedAt, mistakes[] |
| `/stickers` | id, playerId, stickerId, x, y, scale (x and y are null in the box) |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Before sending children's data to a
server, check the rules that apply to you, such as COPPA and GDPR-K. The privacy page in the app says
that nothing leaves the device and must be changed then.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- Tasks are written, not spoken. Children who cannot read yet need a grown-up for the first round.
- There are no sounds or music, only vibration.
- The time limit counts finished games and is checked before each new one.
- The parental gate keeps young children out; it is not a password.
- Mastery is a simple score over recent games, not an assessment.
