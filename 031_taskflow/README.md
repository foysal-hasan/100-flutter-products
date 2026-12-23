# TaskFlow

A task planner that tells you whether your day actually fits.

## Features

**Capture**
- One-line quick add that understands dates, times, repeats, `#project`, `@label`, `!priority` and `~30m` estimates, with a live preview
- Full task form with notes, section, priority, estimate, labels and repeat rules
- Inbox for loose ideas with one-tap filing under a project

**Plan**
- Today view with overdue work, planned hours against your daily capacity, and a goal streak
- "Plan my day": a guided card-by-card review of overdue, undated and current tasks with step undo
- Agenda and month calendar, both showing how full each day is
- Swipe to complete or reschedule; every completion, move and delete can be undone
- Repeating tasks (day, weekday, week, month) that never pile up missed occurrences

**Organise**
- Projects with a goal, deadline, reorderable sections, progress and remaining effort
- Archive, delete with undo, or turn any project into a template
- Templates that create a dated plan from a start date
- Labels across projects, full-text search over titles, notes, subtasks and comments, and saved filters

**Review**
- Notification inbox computed from your tasks: due soon, overdue, overbooked days, deadlines, unsorted inbox
- Logbook of finished work by day and project
- Insights: trend against the previous period, on-time rate, time per project, most productive weekday

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_quick_add.png" alt="Quick add" width="200"><br><sub>Quick add</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_plan_my_day.png" alt="Plan my day" width="200"><br><sub>Plan my day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_notifications.png" alt="Notifications" width="200"><br><sub>Notifications</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_task_detail.png" alt="Task detail" width="200"><br><sub>Task detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_reschedule.png" alt="Reschedule" width="200"><br><sub>Reschedule</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_edit_task.png" alt="Edit task" width="200"><br><sub>Edit task</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_upcoming.png" alt="Upcoming" width="200"><br><sub>Upcoming</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_browse.png" alt="Browse" width="200"><br><sub>Browse</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_project.png" alt="Project" width="200"><br><sub>Project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_edit_project.png" alt="Edit project" width="200"><br><sub>Edit project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_search.png" alt="Search" width="200"><br><sub>Search</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_labels.png" alt="Labels" width="200"><br><sub>Labels</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_templates.png" alt="Templates" width="200"><br><sub>Templates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_template_preview.png" alt="Template preview" width="200"><br><sub>Template preview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_logbook.png" alt="Logbook" width="200"><br><sub>Logbook</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  domain/        entities and pure rules: planning, recurrence, quick_add, task_filter, insights
  data/          JSON mappers and the demo seed
  presentation/  cubits, pages (one file per screen), shared widgets
  core/          REST client, mock server, account, theme, charts
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/tasks` | `id, title, createdAt, notes, projectId?, section?, due?, hasTime, priority, estimate, labelIds[], recurrence?{unit, every, anchorDay}, subtasks[]{title, done}, comments[]{author, body, at}, completedAt?` |
| `/projects` | `id, name, color, goal, sections[], deadline?, archived` |
| `/labels` | `id, name, color` |
| `/filters` | `id, name, query, window, priorities[], labelIds[], projectId?, includeDone, sort` |
| `/templates` | `id, name, description, color, items[]{title, dayOffset?, section, estimate, priority}` |

Each collection needs `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Sign-in uses `/auth/*`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the planning, recurrence, parsing, filter, template and streak rules. Flow tests cover completing with undo, quick add and day planning. The screenshot tour opens every screen on two phone sizes.

## Limitations

- The default backend is simulated on the device; nothing is synchronised.
- Notifications appear inside the app. System push and local reminders are not wired up.
- Quick add understands English phrases only.
- Comments are stored with the task; there is no sharing between accounts.
