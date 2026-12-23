# Newswire

A calm news reader: a briefing that ends, rolling live coverage, highlights you can find again, and a
feed built only from the interests you choose.

## Features

**Reading**
- Front page with a lead story, section filters, live banner and "Continue reading"
- Daily briefing of 3, 5 or 7 stories that opens with breaking news and spreads across sections
- Article reader with progress tracking, text size, serif option, key points and related stories
- Live coverage timeline with an "only key moments" view and per-story alerts

**Personal feed**
- Follow sections, topics and reporters; every recommendation says why it appears
- Mute a topic to hide it from the feed, the briefing and alerts
- Reporter pages with biography, beats and full archive

**Library**
- Bookmarks, plus "I have 3, 5 or 10 minutes", which picks unread stories that fit
- Reading lists: create, rename, delete with undo, track progress and time left
- Paragraph highlights in three colours with notes, exported as Markdown

**Community and alerts**
- Discussions with replies, likes, sorting, a 15-minute edit window and automatic closing after 3 days
- Alerts inbox built from breaking news, followed reporters, keywords, live stories and replies
- Keyword alerts, which can also be created from a search

**Search and habits**
- Full-text archive search with section, date and unread filters, four sort orders and recent searches
- Weekly reading goal, streak, minutes per day, section mix and blind spots
- Searchable history that you can edit or clear

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_today.png" alt="Today" width="200"><br><sub>Today</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_briefing.png" alt="Briefing" width="200"><br><sub>Briefing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_live_coverage.png" alt="Live coverage" width="200"><br><sub>Live coverage</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_article.png" alt="Article" width="200"><br><sub>Article</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_article_highlights.png" alt="Article highlights" width="200"><br><sub>Article highlights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_highlight_sheet.png" alt="Highlight sheet" width="200"><br><sub>Highlight sheet</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_discussion.png" alt="Discussion" width="200"><br><sub>Discussion</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_for_you.png" alt="For you" width="200"><br><sub>For you</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_interests.png" alt="Interests" width="200"><br><sub>Interests</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_topic.png" alt="Topic" width="200"><br><sub>Topic</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_reporter.png" alt="Reporter" width="200"><br><sub>Reporter</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_search_results.png" alt="Search results" width="200"><br><sub>Search results</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_search_filters.png" alt="Search filters" width="200"><br><sub>Search filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_reading_list.png" alt="Reading list" width="200"><br><sub>Reading list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_highlights.png" alt="Highlights" width="200"><br><sub>Highlights</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_you.png" alt="You" width="200"><br><sub>You</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_my_comments.png" alt="My comments" width="200"><br><sub>My comments</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_alerts.png" alt="Alerts" width="200"><br><sub>Alerts</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_keyword_alerts.png" alt="Keyword alerts" width="200"><br><sub>Keyword alerts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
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
  domain/        entities and rules: reading log, interests, briefing, alerts, comments, search
  data/          JSON mappers and seeds
  presentation/  cubits, pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/articles` | id, headline, summary, keyPoints[], paragraphs[], author, place, category, topics[], publishedAt, isBreaking, isSaved |
| `/reporters` | id (name), role, base, bio |
| `/liveStories` | id, title, summary, category, isActive, articleId, updates[] {at, title, body, isKey} |
| `/follows` | id, kind (section, reporter, topic, live, muted), key |
| `/readings` | id (article and day), articleId, at, progress |
| `/readingLists` | id, name, articleIds[], createdAt |
| `/highlights` | id, articleId, paragraph, color, note, createdAt |
| `/comments` | id, articleId, authorId, author, at, body, likes, likedByMe, parentId |
| `/keywordAlerts` | id, phrase, isEnabled |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover reading minutes and streaks, recommendations, the briefing, search ranking, comment
rules, threads and alerts. Flow tests cover commenting, muting and undo. Every screen is also rendered
at 390x844 and 360x640.

## Limitations

- Stories, people and places are fictional and come from an in-memory mock server.
- Alerts appear in the in-app inbox; there are no push notifications.
- Live coverage does not receive new updates while the app is open. Pull to refresh reloads it.
- Reading minutes are estimated from scroll position and article length.
- "Copy to share" uses the clipboard instead of the system share sheet.
