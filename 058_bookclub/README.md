# BookClub

Read a book together, keep your own pace, and talk about it without spoilers.

## Features

**Your shelf**
- Current books on a wooden shelf with the page, daily target and expected finish date
- Reading timer that measures your speed, quick +10 logging, and undo for every entry
- Statuses for reading, want to read, finished and set aside, with ratings and reviews
- Library with search, genres and sorting. Add books it does not have

**Journal**
- Private quotes and thoughts with page numbers, search and copy

**Clubs**
- Join or start a club with a first book and an automatic weekly reading plan
- The plan tells you if you are ahead, on track or behind, and by how many pages
- Discussion with replies. Posts from later pages stay closed until you get there
- Nominate the next book; everyone has two votes and the host starts the winner

**Meetings**
- Schedule, edit and cancel meetings with questions and a "read up to" page
- Saying yes to two overlapping meetings asks you first
- Upcoming, going and past views

**You**
- Yearly goal, reading streak, two-week chart, speed and genres
- Activity feed with replies, reminders, missed plan steps and vote leaders. It never quotes a spoiler
- Follow, mute, block and report readers and posts

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_shelf.png" alt="Shelf" width="200"><br><sub>Shelf</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_book.png" alt="Book" width="200"><br><sub>Book</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_session.png" alt="Session" width="200"><br><sub>Session</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_log_page.png" alt="Log page" width="200"><br><sub>Log page</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_library.png" alt="Library" width="200"><br><sub>Library</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_add_book.png" alt="Add book" width="200"><br><sub>Add book</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_journal.png" alt="Journal" width="200"><br><sub>Journal</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_clubs.png" alt="Clubs" width="200"><br><sub>Clubs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_club.png" alt="Club" width="200"><br><sub>Club</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_club_talk.png" alt="Club talk" width="200"><br><sub>Club talk</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_next_book_vote.png" alt="Next book vote" width="200"><br><sub>Next book vote</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_start_club.png" alt="Start club" width="200"><br><sub>Start club</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_meetings.png" alt="Meetings" width="200"><br><sub>Meetings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_meeting.png" alt="Meeting" width="200"><br><sub>Meeting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_schedule_meeting.png" alt="Schedule meeting" width="200"><br><sub>Schedule meeting</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_your_year.png" alt="Your year" width="200"><br><sub>Your year</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_reader.png" alt="Reader" width="200"><br><sub>Reader</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_muted_and_blocked.png" alt="Muted and blocked" width="200"><br><sub>Muted and blocked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_shelf_dark.png" alt="Shelf dark" width="200"><br><sub>Shelf dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you). It hosts The Slow Chapter, so the host tools are available.

## Architecture

```
lib/
  core/           REST client, mock server, session, theme, shared widgets
  domain/         books, progress, clubs and plans, meetings, people, activity
  data/           JSON mappers and seed records
  presentation/   settings cubit, shared actions, pages, widgets
```

`ReadingRoom` is a read-only snapshot of all collections for the signed-in reader. Pages read from it; rules live in plain functions beside it. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/books` | id, title, author, pages, genre, color, year, blurb, ratingSum, ratingCount |
| `/shelf` | id (= bookId), bookId, status, addedAt, page, rating, review, finishedAt |
| `/sessions` | id, bookId, fromPage, toPage, minutes, at |
| `/notes` | id, bookId, text, page, isQuote, createdAt |
| `/clubs` | id, name, about, genre, color, bookId, hostId, memberIds[], otherMembers, joined, plan[{page, due}], pastBookIds[] |
| `/posts` | id, clubId, bookId, authorId, parentId, body, page, createdAt, likes, liked |
| `/nominations` | id, clubId, bookId, byId, pitch, votes, voted, createdAt |
| `/meetings` | id, clubId, title, place, startsAt, minutes, agenda[], readTo, createdById, guestIds[], otherGoing, going, cancelled |
| `/members` | id, name, handle, bio, joinedAt |
| `/bonds` | id, memberId, kind (`follow`, `mute`, `block`), since |
| `/reports` | id, target, targetId, reason, note, createdAt |

`/shelf`, `/sessions`, `/notes` and `/bonds` belong to the caller. Counts exclude the caller. Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Books, authors and other readers are fictional sample data. There is no connection to a book catalogue.
- The reading timer keeps counting in the background but is lost when the app is closed.
- Meeting reminders appear in the activity feed; there are no push notifications or calendar exports.
