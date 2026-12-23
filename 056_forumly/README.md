# Forumly

A community forum where branching conversations stay readable and good answers rise.

## Features

**Reading**
- Feed of joined communities or everyone, sorted by Hot, New, Top or Discussed
- Search across threads, people and communities with filters for community, flair, period and unanswered questions, plus recent searches
- Saved threads grouped by community, and a compact card mode

**Conversations**
- Nested replies with collapsing, Best / Newest / Oldest order and tappable `@mentions`
- Accepted answers on questions, worth bonus karma for the person who helped
- Up and down votes; votes on your own posts never earn karma
- Edit and delete with undo. Replies that others answered keep their place
- Threads archive after 180 days and turn read only

**Writing**
- Threads with flair, saved drafts, and "Already discussed?" suggestions while you type the title
- Edits in the first five minutes leave no "edited" mark

**Communities**
- Join, leave, or start a community with its own icon, colour and rules
- Moderators pin up to two threads, lock replies, and work through a review queue grouped by post
- Posts with three separate reporters are marked urgent. Every decision can be undone

**People and safety**
- Member profiles with karma, rank and history; follow, mute and block
- Report threads, replies and members with a reason. Reported content is hidden for you at once
- Inbox computed from replies, mentions, accepted answers, followed members, report outcomes and moderation work
- Karma page with rank progress, weekly activity and a breakdown by community

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_feed.png" alt="Feed" width="200"><br><sub>Feed</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_thread.png" alt="Thread" width="200"><br><sub>Thread</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_answered_question.png" alt="Answered question" width="200"><br><sub>Answered question</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_new_thread.png" alt="New thread" width="200"><br><sub>New thread</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_search.png" alt="Search" width="200"><br><sub>Search</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_search_filters.png" alt="Search filters" width="200"><br><sub>Search filters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_communities.png" alt="Communities" width="200"><br><sub>Communities</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_community.png" alt="Community" width="200"><br><sub>Community</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_start_community.png" alt="Start community" width="200"><br><sub>Start community</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_saved.png" alt="Saved" width="200"><br><sub>Saved</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_karma.png" alt="Karma" width="200"><br><sub>Karma</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_moderation.png" alt="Moderation" width="200"><br><sub>Moderation</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_drafts.png" alt="Drafts" width="200"><br><sub>Drafts</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_member.png" alt="Member" width="200"><br><sub>Member</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_report.png" alt="Report" width="200"><br><sub>Report</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_muted_and_blocked.png" alt="Muted and blocked" width="200"><br><sub>Muted and blocked</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_feed_dark.png" alt="Feed dark" width="200"><br><sub>Feed dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (filled in for you). It owns the Balcony Growers community, so the moderation tools are available.

## Architecture

```
lib/
  core/           REST client, mock server, session, theme, shared widgets
  domain/         entities and rules: feed, moderation, karma, inbox, visibility
  data/           JSON mappers and seed records
  presentation/   settings cubit, shared actions, pages, widgets
```

`ForumView` is a read-only snapshot that decides what the signed-in member may see. Every page reads from it, so blocking someone takes effect everywhere at once. More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/communities` | id, name, about, icon, color, rules[], moderatorIds[], createdAt, otherMembers, joined |
| `/threads` | id, communityId, authorId, title, body, flair, createdAt, editedAt, score, vote, saved, pinned, locked, removed, answerId |
| `/replies` | id, threadId, parentId, authorId, body, createdAt, editedAt, score, vote, deleted, removed |
| `/members` | id, name, handle, bio, joinedAt |
| `/bonds` | id, memberId, kind (`follow`, `mute`, `block`), since |
| `/reports` | id, target, targetId, communityId, reporterId, reason, note, status, createdAt, resolvedAt |
| `/drafts` | id, title, body, communityId, flair, updatedAt |

`score` excludes the caller's vote; `vote`, `saved` and `joined` are specific to the caller. Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens every screen on two phone sizes.

## Limitations

- Other members are sample data. They do not answer in real time and there are no push notifications.
- Moderator permissions are checked in the app only; a real server must enforce them too.
- Text posts only. There are no image uploads.
