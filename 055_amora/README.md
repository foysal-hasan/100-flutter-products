# Amora

Calm, grown-up dating: fewer people, better reasons, and a plan for an actual date.

Amora is for adults aged 24 and over. Everyone in the demo is fictional and drawn, not photographed.

## Features

**Discover**
- Swipe or tap through people ordered by fit, with a match score and the reasons behind it
- Full profiles with prompts; like one answer and add a note
- Eight likes a day, undo for the last pass, a second look at people you passed
- Filters for age, distance, gender, intention, shared interests and verification, with a live count

**Match and talk**
- See everyone who likes you, with their note, sorted by newest, fit or distance
- Match screen with first messages built from both profiles
- Chats with search, a "your turn" filter, openers and unmatch with undo

**Dates**
- Suggest a place and time in the chat; accept, decline or cancel
- Checks for short notice and clashing plans
- Copy the plan for a friend, then keep a private note about how it went

**Your profile**
- Prompts, interests, intentions, an eight-question quiz and an illustrated portrait you build yourself
- Completeness hints, a preview of what others see, and a break mode that keeps your matches

**Safety**
- Date of birth check before anything is shown
- Hints on messages about money, links and contact details, before sending and when receiving
- Block, report and unmatch from profiles and chats, or mute a chat; blocking also calls off dates
- Safety centre with advice and a history of blocks and reports

**Preferences**
- Kilometres or miles, safety hints, suggested messages, light and dark mode

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_age_check.png" alt="Age check" width="200"><br><sub>Age check</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_profile_prompts.png" alt="Profile prompts" width="200"><br><sub>Profile prompts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_like_with_note.png" alt="Like with note" width="200"><br><sub>Like with note</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_filters.png" alt="Filters" width="200"><br><sub>Filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_likes.png" alt="Likes" width="200"><br><sub>Likes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_match.png" alt="Match" width="200"><br><sub>Match</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_matches.png" alt="Matches" width="200"><br><sub>Matches</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_chat.png" alt="Chat" width="200"><br><sub>Chat</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_chat_warning.png" alt="Chat warning" width="200"><br><sub>Chat warning</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_plan_date.png" alt="Plan date" width="200"><br><sub>Plan date</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_dates.png" alt="Dates" width="200"><br><sub>Dates</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_date_details.png" alt="Date details" width="200"><br><sub>Date details</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_you.png" alt="You" width="200"><br><sub>You</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_portrait.png" alt="Portrait" width="200"><br><sub>Portrait</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_edit_profile.png" alt="Edit profile" width="200"><br><sub>Edit profile</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_quiz.png" alt="Quiz" width="200"><br><sub>Quiz</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_safety_centre.png" alt="Safety centre" width="200"><br><sub>Safety centre</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_blocked_and_reports.png" alt="Blocked and reports" width="200"><br><sub>Blocked and reports</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_report.png" alt="Report" width="200"><br><sub>Report</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_discover_dark.png" alt="Discover dark" width="200"><br><sub>Discover dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_matches_dark.png" alt="Matches dark" width="200"><br><sub>Matches dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you). New accounts confirm their date of
birth first.

## Architecture

```
lib/
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         profiles, age rules, deck and likes, compatibility, dates, message risks
  data/           JSON mappers and demo records
  presentation/
    cubits/       people, dates, preferences
    pages/        one file per screen
    safety/       block and report flows
    widgets/      portrait painter, swipe card, chat bubbles, match score
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/self` | `id` (account id), `ownerId, birthDate, gender, job, home, intention, interests, prompts, quiz, portrait, isPaused` |
| `/profiles` | `id, name, age, gender, job, home, distanceKm, intention, interests, prompts, portrait, quiz, isVerified, likedYouAt, likedYouNote, likedYourPrompt, decision, decidedAt, yourNote, isEnded, messages` |
| `messages` (nested) | `id, text, isMine, at, isRead, dateId` |
| `/dates` | `id, profileId, idea, place, at, isMine, status, afterglow, note` |
| `/safety` | `id, kind (block, mute, report), targetId, targetName, createdAt, until, reason, note` |

Age, daily likes and blocks must also be enforced on the server.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens
every screen on two phone sizes.

## Limitations

- Everyone is fictional and answers are scripted: replies are canned and proposed dates are accepted.
- The date of birth is self-declared. A real service needs proper age and identity checks; the
  "verified" mark is demo data.
- All accounts on a device share the same demo matches. Your location is not used.
- Reports are stored but nobody reviews them. Message hints use simple patterns and miss things.
