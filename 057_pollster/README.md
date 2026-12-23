# Pollster

Quick polls worth answering: vote first, then see where you stand.

## Features

**Voting**
- Spotlight deck of trending open polls, one question per card
- Three kinds of poll: one answer, several answers with a limit, and ranked choice
- Ranked polls are settled by an instant runoff you can step through round by round
- Change or withdraw a vote while the poll is open, with undo
- Results split by four age groups. Your own age group is optional

**Crowd guesses**
- Predict the winner before you vote and earn ten points per rival answer
- A guess is void once you have seen results, so nobody can cheat by withdrawing

**Asking**
- Create polls with reorderable answers, a category, a duration, and results shown after voting or only at the close
- Edit everything until the first vote; afterwards extend (30 days at most) or close early
- "Ask it again" starts a new poll from any existing one

**Finding polls**
- Search questions and answers, filter by category, status, kind and unanswered
- Sort by Trending, Newest, Ending soon, Most votes or Closest race
- Save polls and get a reminder on their last day

**You**
- Voting profile: agreement with the majority, streak, points, favourite categories, boldest vote
- Activity feed with results, right guesses, reminders, comments and milestones

**People and safety**
- Comments show which side the writer took
- Follow, mute, block and report members, polls and comments

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_spotlight.png" alt="Spotlight" width="200"><br><sub>Spotlight</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_voted.png" alt="Voted" width="200"><br><sub>Voted</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_browse.png" alt="Browse" width="200"><br><sub>Browse</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_browse_filters.png" alt="Browse filters" width="200"><br><sub>Browse filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_poll_results.png" alt="Poll results" width="200"><br><sub>Poll results</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_ranked_ballot.png" alt="Ranked ballot" width="200"><br><sub>Ranked ballot</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_runoff.png" alt="Runoff" width="200"><br><sub>Runoff</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_comments.png" alt="Comments" width="200"><br><sub>Comments</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_new_poll.png" alt="New poll" width="200"><br><sub>New poll</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_my_polls.png" alt="My polls" width="200"><br><sub>My polls</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_own_poll.png" alt="Own poll" width="200"><br><sub>Own poll</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_member.png" alt="Member" width="200"><br><sub>Member</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_report.png" alt="Report" width="200"><br><sub>Report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_muted_and_blocked.png" alt="Muted and blocked" width="200"><br><sub>Muted and blocked</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_spotlight_dark.png" alt="Spotlight dark" width="200"><br><sub>Spotlight dark</sub></td></tr>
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
  core/           REST client, mock server, session, theme, shared widgets
  domain/         poll entities, tally and runoff, ballot rules, discovery, insights, activity
  data/           JSON mappers and seed records
  presentation/   settings cubit, shared actions, pages, widgets
```

`resultsVisible` in `domain/ballot.dart` is the single gate for showing numbers. Lists, details, sharing and insights all ask it. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/polls` | id, category, question, type, maxPicks, reveal, options[{label, votesByAge[4]}], ballots[{order[], count}], voters, authorId, createdAt, endsAt, myPicks[], myAge, votedAt, myGuess, guessLocked, saved |
| `/comments` | id, pollId, authorId, body, createdAt, side, likes, liked |
| `/members` | id, name, handle, bio, joinedAt |
| `/bonds` | id, memberId, kind (`follow`, `mute`, `block`), since |
| `/reports` | id, target, targetId, reason, note, createdAt |

Counts exclude the caller; `myPicks`, `myGuess`, `saved` and `liked` are specific to the caller. Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Votes by other people are sample data and do not move in real time.
- The app hides results it already received. A real server should not send them before they are public.
- Reminders appear in the activity feed; there are no push notifications.
