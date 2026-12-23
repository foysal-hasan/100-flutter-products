# ClassMate

A student planner that knows your week, your marks and what the final exam has to be.

## Features

**Timetable**
- Day view with free periods and a live-lesson marker, and a week time grid
- Several weekly lessons per course, each with its own room
- Clash detection between courses and inside one course
- Lessons follow term dates and disappear during breaks

**Tasks**
- Due dates, priorities, notes and step checklists
- Weekly repeats that skip dates already in the past
- Search, course filter, status filter and sorting; undo after delete

**Grades**
- Weighted gradebook per course with a running trend
- "What do I need?" for a target, and a what-if slider for open components
- Credit-weighted term GPA and overall GPA across terms

**Exams and study**
- Exam countdowns with room, seat and a topic checklist
- Automatic revision plan: open topics spread over the days left, then a review
- Focus timer that logs time to the course, weekly goal, streak and history

**Attendance**
- Present, late, absent or excused per lesson
- Absences left before the minimum, or lessons needed to recover

**Overview**
- Month calendar, a computed inbox, dark mode, account and data export

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_timetable_day.png" alt="Timetable day" width="200"><br><sub>Timetable day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_timetable_week.png" alt="Timetable week" width="200"><br><sub>Timetable week</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_course.png" alt="Course" width="200"><br><sub>Course</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_new_course.png" alt="New course" width="200"><br><sub>New course</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_tasks.png" alt="Tasks" width="200"><br><sub>Tasks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_task.png" alt="Task" width="200"><br><sub>Task</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_new_task.png" alt="New task" width="200"><br><sub>New task</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_exams.png" alt="Exams" width="200"><br><sub>Exams</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_exam_plan.png" alt="Exam plan" width="200"><br><sub>Exam plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_exam_form.png" alt="Exam form" width="200"><br><sub>Exam form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_grades.png" alt="Grades" width="200"><br><sub>Grades</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_gradebook.png" alt="Gradebook" width="200"><br><sub>Gradebook</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_new_mark.png" alt="New mark" width="200"><br><sub>New mark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_attendance.png" alt="Attendance" width="200"><br><sub>Attendance</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_study.png" alt="Study" width="200"><br><sub>Study</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_focus.png" alt="Focus" width="200"><br><sub>Focus</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_calendar.png" alt="Calendar" width="200"><br><sub>Calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_terms.png" alt="Terms" width="200"><br><sub>Terms</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  domain/        entities and rules: planner, gradebook, attendance, exam plan
  data/          JSON mappers, repositories and seed data
  presentation/  cubits, pages and shared widgets
```

`Planner` in `domain/planner.dart` is a read-only snapshot that answers questions across
collections, such as which lessons happen on a date. More in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/terms` | id, name, start, end, recordedGpa, recordedCredits |
| `/breaks` | id, name, start, end |
| `/courses` | id, termId, name, code, teacher, room, color, credits, target, meetings[weekday, startMinute, duration, room], weights[name, percent] |
| `/assignments` | id, title, courseId, due, notes, priority, isDone, repeatWeeks, steps[title, isDone] |
| `/grades` | id, courseId, category, title, score, outOf, date |
| `/attendance` | id, courseId, start, presence |
| `/exams` | id, courseId, title, start, duration, room, seat, topics[title, isDone] |
| `/sessions` | id, courseId, title, start, minutes, examId, isDone |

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
- Reminders appear in the in-app inbox. There are no push notifications.
- The focus timer keeps correct time in the background but does not sound an alarm.
- Letter grades use a fixed US 4.0 scale.
- Timetables repeat weekly; alternating A and B weeks are not supported.
