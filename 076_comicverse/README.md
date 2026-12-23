# ComicVerse

Read comics, track what your longbox is worth, and never miss a release Wednesday.

## Features

**Reading**
- Page-by-page reader with zoom, a page scrubber and right-to-left mode
- Position saved on every turn; the home screen resumes where you stopped
- End-of-issue page with rating, note and the next issue from your list or series
- Reading lists that follow a crossover across series: drag to reorder, swipe to remove

**Collecting**
- Log each physical copy with grade, edition, signature, price paid and storage box
- Price guide per grade that weighs key issues, first issues, age, edition and signatures
- Storage boxes with capacity limits, bulk filing and unfiling
- Missing-issue finder for runs you started, with the cost to complete them

**Pull list**
- Upcoming releases by day, calculated from each series' schedule
- Mark issues as picked up (adds a copy to the longbox) or skipped, with undo
- Monthly budget that warns when planned pulls exceed it

**Insights and inbox**
- Weekly reading chart, genre breakdown, most valuable copies and a filterable reading log
- Inbox for new releases, issues held too long, full boxes, overspend and finished lists

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_home.png" alt="Home" width="200"><br><sub>Home</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_browse.png" alt="Browse" width="200"><br><sub>Browse</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_browse_filters.png" alt="Browse filters" width="200"><br><sub>Browse filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_series_detail.png" alt="Series detail" width="200"><br><sub>Series detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_creator.png" alt="Creator" width="200"><br><sub>Creator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_issue_detail.png" alt="Issue detail" width="200"><br><sub>Issue detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_reader.png" alt="Reader" width="200"><br><sub>Reader</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_reader_finish.png" alt="Reader finish" width="200"><br><sub>Reader finish</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_longbox.png" alt="Longbox" width="200"><br><sub>Longbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_copy_form.png" alt="Copy form" width="200"><br><sub>Copy form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_storage_box.png" alt="Storage box" width="200"><br><sub>Storage box</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_missing_issues.png" alt="Missing issues" width="200"><br><sub>Missing issues</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_pull_list.png" alt="Pull list" width="200"><br><sub>Pull list</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_manage_pulls.png" alt="Manage pulls" width="200"><br><sub>Manage pulls</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_reading_lists.png" alt="Reading lists" width="200"><br><sub>Reading lists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_reading_list_detail.png" alt="Reading list detail" width="200"><br><sub>Reading list detail</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_add_issues.png" alt="Add issues" width="200"><br><sub>Add issues</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_reading_log.png" alt="Reading log" width="200"><br><sub>Reading log</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_home_dark.png" alt="Home dark" width="200"><br><sub>Home dark</sub></td></tr>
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
  app.dart          brand, collections, tabs
  domain/           entities and rules: library, longbox, pulls, alerts, queries
  data/             JSON mappers and seed data
  presentation/     cubits, pages, widgets
  core/             REST client, mock server, account, theme, shared widgets
```

`Library` joins the collections into one read-only view that screens query.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/series` | id, title, writer, artist, publisher, genre, synopsis, color, issueCount, priceCents, nextRelease, cadenceDays, keyIssues, onPullList |
| `/copies` | id, seriesId, issue, grade, paidCents, acquired, boxId, variant, isSigned, notes |
| `/progress` | id (`seriesId-issue`), page, updatedAt, finishedAt, rating, note |
| `/boxes` | id, name, location, capacity |
| `/lists` | id, name, description, issues (`seriesId-issue`, ordered) |
| `/orders` | id (`seriesId-issue`), isPickedUp, resolvedAt, copyId |

Each collection answers `GET`, `POST`, `PUT /:id` and `DELETE /:id`. Accounts use `/auth/*`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

The second command regenerates `screenshots/`.

## Limitations

- Series, creators and publishers are fictional; pages are painted in code, not licensed art.
- Guide values come from a formula, not from sales data.
- No shop is connected. Pickups are recorded by you, and there are no push notifications.
