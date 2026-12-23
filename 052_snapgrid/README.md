# SnapGrid

A photo-sharing app where the feed ends, comments stay kind and the editor is one tap away.

## Features

**Feed and stories**
- Newest-first feed of followed people and tags, with a clear end and suggestions after it
- Carousels of up to five photos, double-tap to like, tappable #tags, @names and places
- Stories that expire after 24 hours, with viewers, likes, close-friends rings and permanent highlights

**Create**
- Studio with a photo library, seven looks and sliders for exposure, contrast, saturation, warmth and vignette
- Reorder photos, add a caption, place, screen-reader description and audience, or switch comments off
- Drafts, editing of published posts, archive, delete with undo, up to three pinned posts

**Discover**
- Explore with search, scene filters, three sort orders and trending tags
- Tag pages you can follow, place pages, creator profiles, follow suggestions
- Private accounts: following sends a request and photos stay locked

**Community**
- Threaded comments with likes, replies and deletion on your own posts
- Activity inbox with grouped likes, comments, replies, mentions and follow-back
- Close friends list, saved albums, and insights with best weekday, top posts and tags

**Safety**
- Block (ends follows both ways), mute for a period, report posts, stories, comments and people
- Hidden-word filter for comments; review everything in Safety

**Preferences**
- Grid columns, like counts, default audience, hidden words, light and dark mode

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_feed.png" alt="Feed" width="200"><br><sub>Feed</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_story.png" alt="Story" width="200"><br><sub>Story</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_post.png" alt="Post" width="200"><br><sub>Post</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_post_menu.png" alt="Post menu" width="200"><br><sub>Post menu</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_likers.png" alt="Likers" width="200"><br><sub>Likers</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_explore.png" alt="Explore" width="200"><br><sub>Explore</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_tag.png" alt="Tag" width="200"><br><sub>Tag</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_creator.png" alt="Creator" width="200"><br><sub>Creator</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_studio_library.png" alt="Studio library" width="200"><br><sub>Studio library</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_studio_looks.png" alt="Studio looks" width="200"><br><sub>Studio looks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_studio_adjust.png" alt="Studio adjust" width="200"><br><sub>Studio adjust</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_post_details.png" alt="Post details" width="200"><br><sub>Post details</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_activity.png" alt="Activity" width="200"><br><sub>Activity</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_profile.png" alt="Profile" width="200"><br><sub>Profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_edit_profile.png" alt="Edit profile" width="200"><br><sub>Edit profile</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_insights.png" alt="Insights" width="200"><br><sub>Insights</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_albums.png" alt="Albums" width="200"><br><sub>Albums</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_album.png" alt="Album" width="200"><br><sub>Album</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_drafts_archive.png" alt="Drafts archive" width="200"><br><sub>Drafts archive</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_close_friends.png" alt="Close friends" width="200"><br><sub>Close friends</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_report.png" alt="Report" width="200"><br><sub>Report</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_safety.png" alt="Safety" width="200"><br><sub>Safety</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_feed_dark.png" alt="Feed dark" width="200"><br><sub>Feed dark</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/28_profile_dark.png" alt="Profile dark" width="200"><br><sub>Profile dark</sub></td></tr>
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
  domain/         photos and looks, posts, feed rules, stories, albums, activity, insights
  data/           JSON mappers and demo records
  presentation/
    cubits/       posts, drafts, stories, albums, preferences
    pages/        one file per screen
    safety/       block, mute and report flows
    widgets/      post card, carousel, scene painter, look editor
```

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Fields |
|---|---|
| `/creators` | `id, name, handle, bio, home, follow, followsMeSince, followers, isPrivate, isCloseFriend` |
| `/posts`, `/drafts` | `id, authorId, photos, postedAt, caption, place, altText, audience, likes, isLiked, recentLikes, comments, commentsOff, isArchived, isPinned, editedAt` |
| `photos` (nested) | `scene, light, seed, look` |
| `comments` (nested) | `id, authorId, text, at, replyToId, likes, isLiked` |
| `/stories` | `id, authorId, frames, isSeen, isLiked, audience, highlight, viewerIds` |
| `/albums` | `id, name, postIds` (`saved` is the default album) |
| `/safety` | `id, kind (block, mute, report), targetId, targetName, createdAt, until, reason, note` |

The signed-in user has the id `me`. To show real photos, replace the painter in
`presentation/widgets/photo_view.dart` with an image and keep the colour matrix.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

`domain_test.dart` covers the rules, `app_test.dart` the main flows, and `screenshots_test.dart` opens
every screen on two phone sizes.

## Limitations

- Photos are painted landscapes from a built-in library. The camera and gallery are not used.
- Other people do not react: likes, comments and follows from others come from the demo data, and
  follow requests to private accounts stay pending.
- Reports are stored but nobody reviews them. There are no push notifications or direct messages.
- Private-account approval of your own followers needs a server and is only stored as a setting.
