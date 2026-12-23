# CodeKata

A pocket dojo for programmers: write small functions, run real tests on the phone, and remember what you learn.

## Features

**Challenges**
- 16 tasks from 8 kyu to 5 kyu, each with example tests, hidden tests and a reference solution
- Editor with highlighting, line numbers, automatic indentation and a symbol key row
- Tests run on the device; failures show expected and actual values, errors show their line
- Endless loops and runaway recursion are stopped and explained
- Hints that open one at a time and cost points; drafts are saved when you leave

**Quizzes**
- 32 questions about real snippets in Dart, Python, JavaScript and SQL
- Correct answers return after 1, 3, 7, 14 and 30 days, mistakes the same day
- Stars, personal notes, rounds per topic and timed sprints

**Library**
- 10 concept notes whose snippets show their real output
- A playground with a console, and saved snippets

**Progress**
- Challenge of the day, daily goal and streak
- Points, ranks, a practice heatmap, weakest topics and badges

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_start.png" alt="Start" width="200"><br><sub>Start</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_challenges.png" alt="Challenges" width="200"><br><sub>Challenges</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_task.png" alt="Task" width="200"><br><sub>Task</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_editor.png" alt="Editor" width="200"><br><sub>Editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_tests_failed.png" alt="Tests failed" width="200"><br><sub>Tests failed</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_tests_passed.png" alt="Tests passed" width="200"><br><sub>Tests passed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_solution.png" alt="Solution" width="200"><br><sub>Solution</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_quizzes.png" alt="Quizzes" width="200"><br><sub>Quizzes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_track.png" alt="Track" width="200"><br><sub>Track</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_question.png" alt="Question" width="200"><br><sub>Question</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_sprint.png" alt="Sprint" width="200"><br><sub>Sprint</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_concept.png" alt="Concept" width="200"><br><sub>Concept</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_playground.png" alt="Playground" width="200"><br><sub>Playground</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_progress.png" alt="Progress" width="200"><br><sub>Progress</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_start_light.png" alt="Start light" width="200"><br><sub>Start light</sub></td></tr>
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
  core/            REST client, mock server, account, theme, widgets, charts
  domain/          challenges, recall, ranks, badges, editor rules
    runtime/       the JavaScript subset: lexer, parser, built-ins, test runner
  data/            JSON mappers, repositories and seed content
  presentation/    cubits, pages, editor and shared widgets
```

`domain/runtime` is plain Dart. `lexer.dart` makes tokens, a chain of parser layers compiles them
into closures, and `runner.dart` runs the tests of a challenge in a fresh scope each. A step limit,
a recursion limit and a size limit keep the app responsive. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/challenges` | id, title, topic, difficulty, description, functionName, starter, tests[arguments, expected, isHidden], hints[], solution, lesson |
| `/attempts` | id (challenge id), code, updatedAt, runs, hintsUsed, sawSolution, solvedAt |
| `/questions` | id, track, topic, prompt, code, options[] (first is right), explanation |
| `/recalls` | id (question id), box, due, seen, correct, isStarred, note |
| `/concepts` | id, title, summary, code, points[] |
| `/days` | id (yyyy-MM-dd), answers, correct, points |
| `/snippets` | id, title, code, updatedAt |
| `/sprints` | id, track, correct, total, at |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Accounts use `/auth/login`,
`/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`test/runtime_test.dart` checks the language, and that every reference solution passes its own
tests. The second command opens every screen on two phone sizes and rewrites `screenshots/`.

## Limitations

- Only JavaScript runs, and only a subset. Classes, regular expressions, promises, generators and
  modules are missing and say so. Dart, Python and SQL snippets are for reading.
- Points and tests are checked on the device, so a real ranking would need a server check.
- The backend is simulated on the device; accounts are for demonstration only.
- Code is set in Roboto Mono, bundled with the app.
