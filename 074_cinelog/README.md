# CineLog

A film diary with half-star ratings, rewatches and friends whose taste you can measure.

## Features

**Diary**
- Log any film with half stars, a review, date, venue, company and tags; log rewatches separately
- List grouped by month with tag filters, or a poster calendar
- Spoiler reviews stay covered until you tap them
- Edit or delete entries, with undo; dates before a film's release are not offered

**Films**
- Search by title, director or actor; filter by genre, decade, seen or unseen and your streaming services
- Film pages with cast, services, your viewings and member reviews
- Person pages with filmography, roles and how much of it you have seen
- Release calendar with reminders in the activity inbox

**Watchlist**
- Sort by date added, length or rating; swipe to remove with undo
- "Tonight" picks a film within your time, mood and services, and favours films that waited longest

**Friends**
- Feed of ratings and reviews with likes, for people you follow or everyone
- Taste match in percent, based on films you both rated
- Activity inbox: openings on your watchlist and friends rating films you care about

**You**
- Yearly goal with pace, statistics per year: genres, months, ratings and directors
- Eight badges with progress, such as Double feature and Completionist
- Lists, plain or ranked, with drag to reorder and percent seen

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_rating.png" alt="Onboarding rating" width="200"><br><sub>Onboarding rating</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_diary.png" alt="Diary" width="200"><br><sub>Diary</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_diary_calendar.png" alt="Diary calendar" width="200"><br><sub>Diary calendar</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_film.png" alt="Film" width="200"><br><sub>Film</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_film_entries.png" alt="Film entries" width="200"><br><sub>Film entries</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_log_film.png" alt="Log film" width="200"><br><sub>Log film</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_person.png" alt="Person" width="200"><br><sub>Person</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_films.png" alt="Films" width="200"><br><sub>Films</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_film_filters.png" alt="Film filters" width="200"><br><sub>Film filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_coming_soon.png" alt="Coming soon" width="200"><br><sub>Coming soon</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_watchlist.png" alt="Watchlist" width="200"><br><sub>Watchlist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_tonight.png" alt="Tonight" width="200"><br><sub>Tonight</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_friends.png" alt="Friends" width="200"><br><sub>Friends</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_member.png" alt="Member" width="200"><br><sub>Member</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_lists.png" alt="Lists" width="200"><br><sub>Lists</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_list.png" alt="List" width="200"><br><sub>List</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_list_add_films.png" alt="List add films" width="200"><br><sub>List add films</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_stats.png" alt="Stats" width="200"><br><sub>Stats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_badges.png" alt="Badges" width="200"><br><sub>Badges</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_diary_light.png" alt="Diary light" width="200"><br><sub>Diary light</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you), or create your own.

## Architecture

```
lib/
  core/          REST client, mock server, session, theme, shared widgets
  domain/        diary, statistics, goal, badges, lists, community, tonight's pick, search
  data/          JSON mappers and seeds
  presentation/  preferences cubit, pages, widgets (posters are drawn in code)
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/films` | id, title, director, releasedOn, minutes, genre, synopsis, tagline, motif, color, cast[] {name, role}, services[], communityStars, isFavourite, watchlistedAt |
| `/viewings` | id, filmId, on, stars (0.5 to 5), review, hasSpoilers, venue, companions, tags[] |
| `/lists` | id, name, description, filmIds[], isRanked |
| `/members` | id, name, bio, isFollowed |
| `/reviews` | id, memberId, filmId, stars, at, text, hasSpoilers, likes, likedByMe |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover rewatches, half stars, statistics, goal pace, taste match, tonight's pick, activity,
search, badges and lists. Flow tests cover logging a film from the watchlist and restoring a deleted
entry. Every screen is also rendered at 390x844 and 360x640.

## Limitations

- Films, people, services and members are fictional and come from an in-memory mock server.
- Your own ratings are not published to other members; the feed contains demo reviews.
- Release reminders appear in the in-app activity inbox; there are no push notifications.
- Service availability is sample data.
