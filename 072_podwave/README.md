# PodWave

A podcast player that remembers your place in every episode, fills playlists by rule and lets you jump
straight to the good part.

## Features

**Player**
- Seekable waveform with chapter marks, previous and next chapter, adjustable skip lengths
- Five speeds, with an "always use for this show" override
- Sleep timer by minutes or at the end of the episode; it counts only while audio plays
- Bookmark a moment with a note and return to that exact second
- Mini-player on every tab; queue and position survive a restart

**Following**
- "New for you" inbox: swipe right to queue, left to dismiss, with undo
- Per-show settings: speed, skip intro, skip credits, add new episodes to the queue
- Show pages with search, unplayed and starred filters, and sorting

**Library**
- Smart playlists: combine unplayed, starred, downloaded, length, age and shows, with a live match count
- Downloads with progress, two at a time, a storage limit and one-tap clean-up of played episodes
- Bookmarks with search, and history split into everything, unfinished and starred

**Discovery and habits**
- Search across shows, hosts, episode notes and chapter titles, with recent searches
- Topic pages and a most-followed chart
- Listening stats: weekly goal, streak, time saved by speed and top shows

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_chapters.png" alt="Onboarding chapters" width="200"><br><sub>Onboarding chapters</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_listen.png" alt="Listen" width="200"><br><sub>Listen</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_new_episodes.png" alt="New episodes" width="200"><br><sub>New episodes</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_discover.png" alt="Discover" width="200"><br><sub>Discover</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_topic.png" alt="Topic" width="200"><br><sub>Topic</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_search.png" alt="Search" width="200"><br><sub>Search</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_show.png" alt="Show" width="200"><br><sub>Show</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_show_settings.png" alt="Show settings" width="200"><br><sub>Show settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_episode.png" alt="Episode" width="200"><br><sub>Episode</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_player.png" alt="Player" width="200"><br><sub>Player</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_sleep_timer.png" alt="Sleep timer" width="200"><br><sub>Sleep timer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_queue.png" alt="Queue" width="200"><br><sub>Queue</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_library.png" alt="Library" width="200"><br><sub>Library</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_smart_playlists.png" alt="Smart playlists" width="200"><br><sub>Smart playlists</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_playlist_editor.png" alt="Playlist editor" width="200"><br><sub>Playlist editor</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_downloads.png" alt="Downloads" width="200"><br><sub>Downloads</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_bookmarks.png" alt="Bookmarks" width="200"><br><sub>Bookmarks</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_stats.png" alt="Stats" width="200"><br><sub>Stats</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_listen_light.png" alt="Listen light" width="200"><br><sub>Listen light</sub></td></tr>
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
  domain/        playback, chapters, library, smart playlists, listening statistics
  data/          JSON mappers and seeds
  presentation/  cubits (player, downloads, preferences), pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/shows` | id, title, host, topic, about, color, motif, schedule, followers, isSubscribed |
| `/episodes` | id, showId, title, notes, seconds, number, publishedAt, chapters[] {title, start} |
| `/showSettings` | id (show), speed, introSkip, outroSkip, autoQueue |
| `/episodeStates` | id (episode), position, isPlayed, isStarred, isDownloaded, isArchived, lastPlayedAt |
| `/sessions` | id (episode and day), episodeId, day, listened, covered |
| `/bookmarks` | id, episodeId, position, note, createdAt |
| `/playlists` | id, name, unplayedOnly, starredOnly, downloadedOnly, maxMinutes, withinDays, showIds[], sort |

All durations are in seconds. Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and
`/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover the sleep timer, chapter jumps, credits, completion, the inbox, storage limits, smart
playlists and statistics. Flow tests cover resuming, creating a playlist and restoring a cleared queue.
Every screen is also rendered at 390x844 and 360x640.

## Limitations

- There is no audio. A clock advances playback, so every feature around it behaves as it would with sound.
- Downloads are simulated: progress and sizes are calculated, but no file is stored.
- Shows, episodes and people are fictional and come from an in-memory mock server.
- New episodes are queued when the app opens, not in the background.
