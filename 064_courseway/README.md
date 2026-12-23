# Courseway

Short written courses with real projects, a study plan that adapts and certificates that mean something.

## Features

**Courses**
- Eight complete courses with 28 written lessons: key ideas, examples, tips and code listings
- Catalogue with search over courses, lessons and teachers, plus level, length and saved filters and four sort orders
- Learning paths that combine courses, teacher pages with a follow button, free first lesson
- Four text sizes in the reader; hold any paragraph to quote it in a note

**From lesson to certificate**
- Lessons unlock in order and finish with a question answered right
- A practical project with a draft, a minimum length and a checklist
- A final quiz with a 70% pass mark, three attempts a day and explained answers
- A designed certificate with a stable number to copy into a CV

**Planning**
- Choose study days and minutes; every open lesson is scheduled from that
- Missed days move forward by themselves, study done today is taken into account
- A focus course goes first, and every course shows its expected finish date
- Weekly goal with a streak, study time per week and per course

**Together and alone**
- Questions per course or lesson with votes, teacher answers, solutions and similar-question hints
- Reviews with a rating distribution, open after half of the lessons
- A notebook with search, pins, course filter and Markdown export
- Inbox for answers, open steps, today's plan and course updates

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_plan.png" alt="Onboarding plan" width="200"><br><sub>Onboarding plan</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_onboarding_certificate.png" alt="Onboarding certificate" width="200"><br><sub>Onboarding certificate</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_learning_path.png" alt="Learning path" width="200"><br><sub>Learning path</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_course_preview.png" alt="Course preview" width="200"><br><sub>Course preview</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_course_progress.png" alt="Course progress" width="200"><br><sub>Course progress</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_lesson.png" alt="Lesson" width="200"><br><sub>Lesson</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_lesson_check.png" alt="Lesson check" width="200"><br><sub>Lesson check</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_new_note.png" alt="New note" width="200"><br><sub>New note</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_project.png" alt="Project" width="200"><br><sub>Project</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_quiz.png" alt="Quiz" width="200"><br><sub>Quiz</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_quiz_result.png" alt="Quiz result" width="200"><br><sub>Quiz result</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_certificate.png" alt="Certificate" width="200"><br><sub>Certificate</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_discussion.png" alt="Discussion" width="200"><br><sub>Discussion</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_question.png" alt="Question" width="200"><br><sub>Question</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_ask.png" alt="Ask" width="200"><br><sub>Ask</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_reviews.png" alt="Reviews" width="200"><br><sub>Reviews</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_teacher.png" alt="Teacher" width="200"><br><sub>Teacher</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_my_learning.png" alt="My learning" width="200"><br><sub>My learning</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_study_plan.png" alt="Study plan" width="200"><br><sub>Study plan</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_study_rhythm.png" alt="Study rhythm" width="200"><br><sub>Study rhythm</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_notebook.png" alt="Notebook" width="200"><br><sub>Notebook</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_explore_dark.png" alt="Explore dark" width="200"><br><sub>Explore dark</sub></td></tr>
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
  domain/                  enrolment stages, study plan, catalogue, notes, community
  data/                    JSON mappers, course texts, mock seed
  presentation/
    cubits/                preferences and the learner's lists
    pages/                 one file per screen
    widgets/               covers, reader blocks, certificate, curriculum
  core/                    REST client, mock server, theme, shared widgets
```

Course texts are written in a small line format (`data/content/`) and parsed into the same JSON a
server would send. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Access | Fields |
|---|---|---|
| `/courses` | read | `id, title, teacherId, category, level, color, about, outcomes[], lessons[{id, title, minutes, blocks[{kind, text}], check}], quiz[], project{title, brief, rubric[]}, learners, updatedAt` |
| `/teachers` | read | `id, name, role, bio` |
| `/paths` | read | `id, title, description, color, courseIds[]` |
| `/enrolments` | read, write | `id` (course id)`, enrolledAt, completed{lessonId: time}, attempts[{at, score}], project{text, checked[], submittedAt}, certifiedAt, isFocus` |
| `/studylog` | read, write | `id, courseId, lessonId, at, minutes` |
| `/notes` | read, write | `id, courseId, lessonId, text, quote, updatedAt, pinned` |
| `/threads` | read, write | `id, courseId, lessonId, author, title, body, at, votes, hasVoted, solvedBy, replies[{id, author, text, at, isTeacher}]` |
| `/reviews` | read, write | `id, courseId, author, rating, text, at` |
| `/profiles` | read, write | `id, saved[], following[], readNotices[]` |

`check` and `quiz` entries are `{question, options[], answer, why}`. Sign-in uses `/auth/login`,
`/auth/register`, `/auth/forgot` and `/auth/me`. A production server should grade quizzes and issue
certificates itself.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Data lives in an in-app mock backend; other learners and teachers are fictional and do not reply.
- Projects are self-assessed with a checklist. Nobody reviews them.
- Certificates are issued by the demo app and are not accredited.
- Study minutes are the planned length of each finished lesson, not measured reading time.
- Lessons are text only, without images or video.
