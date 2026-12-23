# Staffly

People management for small companies: who is in, who is off, how many hours, and what a new colleague still needs.

## Features

**Leave**
- Requests for annual, sick, parental and unpaid leave, half days included
- Balance with pro-rata entitlement, split correctly across New Year
- Checks before sending: weekends, public holidays, overlaps, balance, colleagues away
- Approve or reject with a reason, undo, cancel before the start
- Team calendar by month and department

**Time**
- Clock in and out with break and place of work; forgotten clocks are flagged
- Weekly timesheet against a target that drops for holidays and leave
- Corrections with overlap checks; weeks close after two weeks

**People**
- Directory with live presence, departments and a collapsible organisation chart
- Profiles with reporting line, documents and expiry reminders
- Onboarding checklist created with every new hire
- News with read confirmation, birthdays and anniversaries

**Control**
- Roles: employee, team manager (whole reporting line), HR admin. Nobody decides on their own leave
- Private details visible only to the person, their managers and HR
- Reports: headcount, absence, leave per month, overtime, CSV export
- Inbox from live data and an audit trail

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_home.png" alt="Home" width="200"><br><sub>Home</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_clock_out.png" alt="Clock out" width="200"><br><sub>Clock out</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_people.png" alt="People" width="200"><br><sub>People</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_employee.png" alt="Employee" width="200"><br><sub>Employee</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_organisation.png" alt="Organisation" width="200"><br><sub>Organisation</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_department.png" alt="Department" width="200"><br><sub>Department</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_leave.png" alt="Leave" width="200"><br><sub>Leave</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_request_leave.png" alt="Request leave" width="200"><br><sub>Request leave</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_requests.png" alt="Requests" width="200"><br><sub>Requests</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_leave_request.png" alt="Leave request" width="200"><br><sub>Leave request</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_team_calendar.png" alt="Team calendar" width="200"><br><sub>Team calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_time.png" alt="Time" width="200"><br><sub>Time</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_add_time.png" alt="Add time" width="200"><br><sub>Add time</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_timesheet.png" alt="Timesheet" width="200"><br><sub>Timesheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_who_is_in.png" alt="Who is in" width="200"><br><sub>Who is in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_news.png" alt="News" width="200"><br><sub>News</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_news_form.png" alt="News form" width="200"><br><sub>News form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_holidays.png" alt="Holidays" width="200"><br><sub>Holidays</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_onboarding_checklist.png" alt="Onboarding checklist" width="200"><br><sub>Onboarding checklist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_new_employee.png" alt="New employee" width="200"><br><sub>New employee</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_reports.png" alt="Reports" width="200"><br><sub>Reports</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_audit_trail.png" alt="Audit trail" width="200"><br><sub>Audit trail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`. Change the role in Settings under "Working as".

## Architecture

```
lib/
  core/           REST client, mock backend, account, theme, widgets
  domain/         employees, access, leave rules, time, onboarding, reports
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (preferences, PeopleDesk use cases), pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/employees` | id, name, role, department, email, phone, city, joined, birthday, managerId, leaveAllowance, weeklyHours, emergencyContact (the signed-in user is `me`) |
| `/leave` | id, employeeId, start, end, type, halfDay, reason, status, decidedBy, comment |
| `/holidays` | id, date, name |
| `/time_entries` | id, employeeId, start, end, breakMinutes, remote, note |
| `/onboarding` | id, employeeId, startDate, tasks[title, owner, day, doneAt, doneBy] |
| `/documents` | id, employeeId, name, added, expires |
| `/announcements` | id, title, body, author, at, isPinned, readBy[] |
| `/audit` | id, area, actor, summary, at |

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- The backend is simulated on the device; colleagues are sample data.
- The role is a local setting. A real server must enforce who may see and change what.
- Documents are entries with a name and date, not uploaded files.
- The 30-minute break above six hours and the holidays are examples, not legal advice.
- Reminders appear in the inbox; there are no push notifications.
