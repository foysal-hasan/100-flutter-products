# Hirely

A job search you can keep in your head: see why a role fits, apply in minutes and track every conversation, interview and offer.

## Features

**Find**
- Search by title, skill, company or city, with filters for field, level, type, salary and remote work
- Explained match score: skills, salary goal, place and experience, each shown separately
- Salary check against comparable open roles, similar roles, closing dates
- Saved jobs, and saved searches that count new matches

**Companies**
- Profile, open roles, follow, and anonymous reviews you can write, edit and delete

**Apply**
- Three steps: CV and letter, screening questions, review
- Several CVs and reusable cover letters with `{company}`, `{role}` and `{name}` placeholders
- Rules for closed jobs, duplicates and a 90-day wait before applying again

**Track**
- Application page with status track, dated history, private notes and undo
- Interviews with clash detection and a preparation checklist
- Follow-up reminders after a chosen number of silent days
- Offers side by side: total, base, pay per working day, holidays, office days
- Recruiter messages with quick replies, and an inbox computed from live data

**Profile**
- Experience, education, skills in demand, and a strength score with next steps

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_home.png" alt="Home" width="200"><br><sub>Home</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_updates.png" alt="Updates" width="200"><br><sub>Updates</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_jobs.png" alt="Jobs" width="200"><br><sub>Jobs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_job.png" alt="Job" width="200"><br><sub>Job</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_company.png" alt="Company" width="200"><br><sub>Company</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_review_form.png" alt="Review form" width="200"><br><sub>Review form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_apply_documents.png" alt="Apply documents" width="200"><br><sub>Apply documents</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_apply_sent.png" alt="Apply sent" width="200"><br><sub>Apply sent</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_saved.png" alt="Saved" width="200"><br><sub>Saved</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_applications.png" alt="Applications" width="200"><br><sub>Applications</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_application.png" alt="Application" width="200"><br><sub>Application</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_offer.png" alt="Offer" width="200"><br><sub>Offer</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_compare_offers.png" alt="Compare offers" width="200"><br><sub>Compare offers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_interviews.png" alt="Interviews" width="200"><br><sub>Interviews</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_interview.png" alt="Interview" width="200"><br><sub>Interview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_add_interview.png" alt="Add interview" width="200"><br><sub>Add interview</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_messages.png" alt="Messages" width="200"><br><sub>Messages</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_chat.png" alt="Chat" width="200"><br><sub>Chat</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_profile_form.png" alt="Profile form" width="200"><br><sub>Profile form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_experience_form.png" alt="Experience form" width="200"><br><sub>Experience form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_skills.png" alt="Skills" width="200"><br><sub>Skills</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_documents.png" alt="Documents" width="200"><br><sub>Documents</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_document_form.png" alt="Document form" width="200"><br><sub>Document form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234`.

## Architecture

```
lib/
  core/           REST client, mock backend, account, theme, widgets
  domain/         jobs, match score, filters, applications, interviews, offers
  data/           JSON mappers, repositories, seed data
  presentation/   cubits (preferences, CareerDesk use cases), pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/jobs` | id, title, companyId, company, location, remote, type, field, level, salaryMin, salaryMax, posted, closes, about, requirements[], skills[], benefits[], questions[] |
| `/companies` | id, name, industry, city, employees, founded, about |
| `/reviews` | id, companyId, role, rating, pros, cons, at, isMine |
| `/follows` | id (company id) |
| `/saved_jobs` | id (job id), at |
| `/saved_searches` | id, name, query, type, field, level, remoteOnly, minSalary, lastSeen, alerts |
| `/profile` | id, headline, location, about, skills[], education, desiredSalary, openToRemote, experience[id, title, company, start, end, summary] |
| `/applications` | id, jobId, date, status, documentId, letter, answers{}, events[at, text, isNote], offer{base, bonusPercent, holidays, officeDays, replyBy} |
| `/interviews` | id, applicationId, kind, start, minutes, place, done[] |
| `/documents` | id, kind, name, body, updated |
| `/conversations` | id, jobId, person, title, unread, messages[text, at, mine] |

`/saved_jobs`, `/follows`, `/profile` and everything below it belong to the signed-in user.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Jobs, companies and people are fictional; the backend is simulated on the device.
- Applications are stored, not sent. You move the status yourself, and recruiters do not reply.
- CVs are text. The app does not read or create PDF files.
- Reminders appear in the inbox; there are no push notifications.
- Changing the currency changes the symbol, not the amounts.
