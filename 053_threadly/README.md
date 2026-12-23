# Threadly

A text network for people who like sentences: notes, threads and a feed you can finish.

## Features

**Writing**
- Notes of 280 characters, threads of up to ten parts with a budget per part, quotes and replies
- Polls with two to four options; results stay hidden until you vote or the poll closes
- Cover text for spoilers, edit within 30 minutes with a public edit history, drafts, undo after posting
- Choose who can reply: everyone, people you follow, or people you mention

**Reading**
- For you (ranked by conversation and freshness), Following (strictly newest first) and circles as tabs
- Reader view turns a whole thread into one page with reading time
- Threads show what a note answers above it and replies below; authors can hide replies

**Finding and keeping**
- Search by words, `#tags` and `from:name`, filter by people or polls, sort by top or latest
- Recent searches, trending tags, writer suggestions
- Bookmarks with search, circles you can create, edit and pin

**People**
- Activity inbox with grouped likes and reposts, replies, quotes, mentions and followers
- Profiles with a pinned note, followers and following, and a writing habit page with streak and heatmap

**Safety**
- Block (ends follows both ways), mute for a period, report notes and people, muted words with a live count

**Preferences**
- Text size, start feed, covered notes, default reply rule, light and dark mode

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_for_you.png" alt="For you" width="200"><br><sub>For you</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_following.png" alt="Following" width="200"><br><sub>Following</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_circle_feed.png" alt="Circle feed" width="200"><br><sub>Circle feed</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_thread.png" alt="Thread" width="200"><br><sub>Thread</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_note_history.png" alt="Note history" width="200"><br><sub>Note history</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_reactions.png" alt="Reactions" width="200"><br><sub>Reactions</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_reader.png" alt="Reader" width="200"><br><sub>Reader</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_compose_thread.png" alt="Compose thread" width="200"><br><sub>Compose thread</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_note_menu.png" alt="Note menu" width="200"><br><sub>Note menu</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_search_discover.png" alt="Search discover" width="200"><br><sub>Search discover</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_search_results.png" alt="Search results" width="200"><br><sub>Search results</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_writer.png" alt="Writer" width="200"><br><sub>Writer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_bookmarks.png" alt="Bookmarks" width="200"><br><sub>Bookmarks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_drafts.png" alt="Drafts" width="200"><br><sub>Drafts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_circles.png" alt="Circles" width="200"><br><sub>Circles</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_circle.png" alt="Circle" width="200"><br><sub>Circle</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_new_circle.png" alt="New circle" width="200"><br><sub>New circle</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_followers.png" alt="Followers" width="200"><br><sub>Followers</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_edit_profile.png" alt="Edit profile" width="200"><br><sub>Edit profile</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_writing_habit.png" alt="Writing habit" width="200"><br><sub>Writing habit</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_muted_words.png" alt="Muted words" width="200"><br><sub>Muted words</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_report.png" alt="Report" width="200"><br><sub>Report</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_safety.png" alt="Safety" width="200"><br><sub>Safety</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/29_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/30_for_you_dark.png" alt="For you dark" width="200"><br><sub>For you dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/31_thread_dark.png" alt="Thread dark" width="200"><br><sub>Thread dark</sub></td></tr>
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
  core/           REST client, mock backend, session, theme, shared widgets
  domain/         notes, polls, timeline and thread rules, search, activity, writing habit
  data/           JSON mappers and demo records
  presentation/
    cubits/       notes and preferences
    pages/        one file per screen
    safety/       block, mute and report flows
    widgets/      note tile, composer parts, poll, artwork
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/writers` | `id, name, handle, bio, link, isFollowed, followsMeSince, followers, joinedAt` |
| `/notes` | `id, authorId, body, postedAt, parentId, quoteId, ballot, warning, replyRule, likes, reposts, isLiked, isReposted, isBookmarked, isPinned, isHidden, recentLikes, recentReposts, revisions` |
| `ballot` (nested) | `options (label, votes), closesAt, myVote` |
| `/circles` | `id, name, about, memberIds, isPinned` |
| `/drafts` | `id, parts, savedAt, replyToId, quoteId` |
| `/safety` | `id, kind (block, mute, report), targetId, targetName, createdAt, until, reason, note` |

The signed-in user has the id `me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens
every screen on two phone sizes.

## Limitations

- Other people do not react: likes, replies and follows from others come from the demo data.
- The whole timeline is loaded at once. A real server should page it.
- Reply rules, hidden replies and edit windows are enforced on the device and need a server check too.
- Reports are stored but nobody reviews them. There are no push notifications and no images.
