# MediMate

Medication schedule, stock and health log for you and the people you look after.

## Features

**Every day**
- Doses grouped by time, with one tap to take, take all, or undo
- Record another time, or skip with a reason; correct any earlier day
- Late, due and missed states based on a grace period you choose
- As-needed medication checked against the limits you entered yourself

**Medication**
- Tablets, capsules, liquids, drops, inhalers and injections drawn in their own colour
- Daily, certain days, every few days or as needed; courses with a last day; pause and resume
- Changing a schedule keeps earlier doses intact

**Stock**
- Every dose lowers the stock, every undo restores it
- Run-out date worked out from the real schedule, with refill history and cost

**History and health**
- Month calendar, share of doses taken, on-time share and streak, per medication too
- Blood pressure, heart rate, glucose, weight and temperature with charts
- Doctors, pharmacy and visits with questions to ask, linked to what they prescribed
- Text summary for an appointment

**Account**
- Separate schedules for family members
- Alerts for late doses, low stock, ending courses and visits
- Grace period, refill warning, 12 or 24-hour clock, light and dark themes

MediMate records what you enter. It never suggests a dose, a time or a limit.

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_dose.png" alt="Dose" width="200"><br><sub>Dose</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_skip_dose.png" alt="Skip dose" width="200"><br><sub>Skip dose</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_as_needed.png" alt="As needed" width="200"><br><sub>As needed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_switch_person.png" alt="Switch person" width="200"><br><sub>Switch person</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_cabinet.png" alt="Cabinet" width="200"><br><sub>Cabinet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_medication.png" alt="Medication" width="200"><br><sub>Medication</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_refill.png" alt="Refill" width="200"><br><sub>Refill</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_new_medication.png" alt="New medication" width="200"><br><sub>New medication</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_day.png" alt="Day" width="200"><br><sub>Day</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_visit_summary.png" alt="Visit summary" width="200"><br><sub>Visit summary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_health.png" alt="Health" width="200"><br><sub>Health</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_blood_pressure.png" alt="Blood pressure" width="200"><br><sub>Blood pressure</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_visit.png" alt="Visit" width="200"><br><sub>Visit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_doctor.png" alt="Doctor" width="200"><br><sub>Doctor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_edit_contact.png" alt="Edit contact" width="200"><br><sub>Edit contact</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_people.png" alt="People" width="200"><br><sub>People</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  core/           REST client, mock server, session, theme, shared widgets
  domain/         schedule rules, dose book, stock forecast, alerts, summary
  data/           JSON mappers and seed data
  presentation/   cubits, pages, widgets
```

`DoseBook` answers every schedule and adherence question without touching the UI.
Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/medications` | id, personId, name, strength, form, color, repeat, weekdays[], intervalDays, times[], quantity, stock, startDate, endDate, pausedFrom, meal, contactId, notes, minHoursBetween, maxPerDay |
| `/doses` | id, medicationId, day, minutes, status, at, quantity, note |
| `/refills` | id, medicationId, at, quantity, cost |
| `/people` | id, name, relation, color |
| `/contacts` | id, kind, name, specialty, phone, address |
| `/visits` | id, personId, contactId, at, purpose, notes |
| `/measurements` | id, personId, kind, value, secondValue, at, note |

Times are minutes after midnight. Each collection supports list, create, replace and delete.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover repeat rules, dose states, adherence, streaks, run-out dates, as-needed limits, alerts and the summary.

## Limitations

- No push notifications: late doses appear inside the app only.
- Stock and dose records are two requests; a real backend should update them in one transaction.
- Measurements are entered by hand, without ranges or interpretation.
- Medication names in the demo are fictional.
