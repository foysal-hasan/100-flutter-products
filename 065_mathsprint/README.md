# MathSprint

Mental maths in one-minute sprints, with a map of every times-table fact you know.

## Features

**Runs**
- Eight skills with eight levels each: the four operations, missing numbers, squares and roots, percentages, order of operations
- Sprint, marathon, one strike and practice; missed practice problems show their solution and return
- A daily set of 20 problems that is the same on every device, with a streak
- Race your record: your best run moves in the second lane at its original pace
- Levels adapt by rule: 12 answers, 90% right and under the target time move you up; two weak runs in a row move you down

**Times tables**
- A heat map of all 66 facts from 2 × 2 to 12 × 12, coloured by speed and accuracy
- Multiplication, division and missing-number answers all feed the same fact
- Trouble spots with a drill that asks each fact both ways, dot pictures and related facts

**Learn**
- Ten mental-maths tricks with worked examples, step-by-step reveals, the reason they work and matching practice

**Together**
- Up to six players on one device with separate levels, records and goals
- Split-screen duel in which each player gets problems at their own level; head-to-head record
- Worksheets with an answer key to copy and print

**Your way**
- Saved mixes of skills, level and length with a live preview
- History with every answer and its time, speed by skill, six awards, a coach tip for the next step
- Sprint length, automatic checking, calculator number order, rival on or off

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_tables.png" alt="Onboarding tables" width="200"><br><sub>Onboarding tables</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_onboarding_duel.png" alt="Onboarding duel" width="200"><br><sub>Onboarding duel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_train.png" alt="Train" width="200"><br><sub>Train</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_skill.png" alt="Skill" width="200"><br><sub>Skill</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_sprint.png" alt="Sprint" width="200"><br><sub>Sprint</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_daily_set.png" alt="Daily set" width="200"><br><sub>Daily set</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_result.png" alt="Result" width="200"><br><sub>Result</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_tables.png" alt="Tables" width="200"><br><sub>Tables</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_table.png" alt="Table" width="200"><br><sub>Table</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_fact.png" alt="Fact" width="200"><br><sub>Fact</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_tricks.png" alt="Tricks" width="200"><br><sub>Tricks</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_trick.png" alt="Trick" width="200"><br><sub>Trick</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_mix_editor.png" alt="Mix editor" width="200"><br><sub>Mix editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_worksheet.png" alt="Worksheet" width="200"><br><sub>Worksheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_duel_setup.png" alt="Duel setup" width="200"><br><sub>Duel setup</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_duel.png" alt="Duel" width="200"><br><sub>Duel</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_progress.png" alt="Progress" width="200"><br><sub>Progress</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_awards.png" alt="Awards" width="200"><br><sub>Awards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_history.png" alt="History" width="200"><br><sub>History</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_players.png" alt="Players" width="200"><br><sub>Players</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_player_form.png" alt="Player form" width="200"><br><sub>Player form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_train_dark.png" alt="Train dark" width="200"><br><sub>Train dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

No account is needed. Three sample players are included; add your own from the avatar in the top bar.

## Architecture

```
lib/
  app.dart                 composition root: brand, providers, tabs
  domain/                  problem generation, runs, levels, facts, daily set, coach
  data/                    JSON mappers, trick texts, mock seed
  presentation/
    cubits/                run clock and answers, duel, preferences, recording
    pages/                 one file per screen
    widgets/               running track, number pad, problem board, tiles
  core/                    REST client, mock server, theme, shared widgets
```

Problem generation is tested against an independent evaluator for every skill and level.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Access | Fields |
|---|---|---|
| `/players` | read, write | `id, name, icon, color, createdAt, levels{skill: level}, weeklyGoal` |
| `/runs` | read, write | `id, playerId, kind, title, skill?, level, at, ms, limitSeconds, answers[{s: skill, q: text, a: answer, f: fact?, g: given, ms}]` |
| `/presets` | read, write | `id, name, skills[], level, seconds, count` |
| `/duels` | read, write | `id, firstId, secondId, firstScore, secondScore, at` |
| `/tricks` | read | `id, title, skill, drill, summary, why, examples[{problem, steps[], answer}]` |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Players and runs live on the device; there is no sync between devices.
- Answers are whole numbers that are not negative. There are no fractions or decimals.
- Response times are measured in steps of a tenth of a second.
- Worksheets are copied as text. The app does not print or create PDF files.
- Duels are for two people on one device, not online.
