# FocusDial

A kitchen-timer style focus timer that plans your day in rounds and learns when you work best.

## Features

**Timer**
- Turn the ring to set a round, or pick a rhythm: Classic, Deep work, Quick start, Flow
- Flow counts up until you stop and gives back a fifth of the time as rest
- Runs against the clock: accurate after the app was suspended, and rounds that ended while it was closed are still logged
- End early and keep the minutes; pauses are never counted
- Full-screen mode for both orientations, guided breathing during breaks
- Custom rhythms with a to-scale preview of the cycle

**Plan**
- Book tasks into the day in rounds, with overlap detection and suggested free slots
- Forecast of focus time and when the day ends; rounds fill in as you work
- Carry unfinished blocks over from yesterday

**Tasks and projects**
- Estimates in rounds, with a tally that shows overruns and a hint based on your own accuracy
- Projects with weekly goals and six-week trends

**Reflection**
- Note distractions while working, rate each round and leave a note for next time
- History by day and project; add or correct sessions; copy everything as CSV
- Insights: trend, goal streak, best hours heatmap, project split, distraction ranking
- Nine milestones computed from your sessions

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_timer.png" alt="Timer" width="200"><br><sub>Timer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_timer_running.png" alt="Timer running" width="200"><br><sub>Timer running</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_focus_mode.png" alt="Focus mode" width="200"><br><sub>Focus mode</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_session_review.png" alt="Session review" width="200"><br><sub>Session review</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_breathe.png" alt="Breathe" width="200"><br><sub>Breathe</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_plan.png" alt="Plan" width="200"><br><sub>Plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_book_time.png" alt="Book time" width="200"><br><sub>Book time</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_tasks.png" alt="Tasks" width="200"><br><sub>Tasks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_task.png" alt="Task" width="200"><br><sub>Task</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_edit_task.png" alt="Edit task" width="200"><br><sub>Edit task</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_project.png" alt="Project" width="200"><br><sub>Project</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_edit_project.png" alt="Edit project" width="200"><br><sub>Edit project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_insights_patterns.png" alt="Insights patterns" width="200"><br><sub>Insights patterns</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_history.png" alt="History" width="200"><br><sub>History</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_session.png" alt="Session" width="200"><br><sub>Session</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_milestones.png" alt="Milestones" width="200"><br><sub>Milestones</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_rhythms.png" alt="Rhythms" width="200"><br><sub>Rhythms</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_edit_rhythm.png" alt="Edit rhythm" width="200"><br><sub>Edit rhythm</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_timer_light.png" alt="Timer light" width="200"><br><sub>Timer light</sub></td></tr>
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
  domain/        focus (entities), timer (state machine), plan, insights
  data/          JSON mappers, timer_store (saved timer), demo seed
  presentation/  cubits, pages (one file per screen), shared widgets
  core/          REST client, mock server, theme, charts
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/sessions` | `id, startedAt, minutes, taskId?, completed, rating, note, distractions[]` |
| `/tasks` | `id, title, estimate, projectId?, notes, done` |
| `/projects` | `id, name, color, weeklyGoal` |
| `/plan` | `id, day, start, rounds, length, taskId, presetId` |
| `/presets` | `id, name, focus, shortBreak, longBreak, rounds, openEnded` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. The running timer itself is kept on the device.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests drive the timer with a fake clock (pauses, early ends, counting up, restarts) and cover planning, insights and the CSV export. Flow tests turn the dial, run a round and try to double-book. The screenshot tour opens every screen on two phone sizes.

## Limitations

- The default backend is simulated on the device; nothing is synchronised.
- When a round ends while the app is in the background there is no system notification or sound; it is logged when you return.
- The app does not block other apps or silence the phone.
