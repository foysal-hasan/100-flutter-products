# TuneLoft

A music player with mixes built from what you play, lyrics that follow the song and a queue that never
loses its order.

## Features

**Player**
- Shuffle that keeps the current song and restores the original order, repeat all and repeat one
- Crossfade, sleep timer, and similar songs when the queue ends
- Queue you can reorder, clear with undo, and save as a playlist; it survives a restart
- Synced lyrics: the active line stays in view, and a tap jumps to it
- Five-band equalizer with presets, custom curves and automatic volume protection

**Discovery**
- Daily mixes: your favourites in each genre, then matching songs you have not played
- Radio from any song, matched by genre, tempo and energy with a limit per artist
- New releases by artists you follow, with a badge on Home
- Search across songs, artists, albums, playlists and lyrics, with filters and recent searches

**Library**
- Playlists: create, edit, reorder, swipe to remove, sort five ways, suggestions that fit
- Liked songs, saved albums and followed artists
- Artist pages ranked by your own plays, with similar artists

**Replay**
- Minutes, top songs, top artists and favourite hours for 7 days, 30 days or all time
- Save your top songs as a playlist; browse or clear the full history

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_lyrics.png" alt="Onboarding lyrics" width="200"><br><sub>Onboarding lyrics</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_home.png" alt="Home" width="200"><br><sub>Home</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_mix.png" alt="Mix" width="200"><br><sub>Mix</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_new_releases.png" alt="New releases" width="200"><br><sub>New releases</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_search.png" alt="Search" width="200"><br><sub>Search</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_genre.png" alt="Genre" width="200"><br><sub>Genre</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_search_lyrics.png" alt="Search lyrics" width="200"><br><sub>Search lyrics</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_artist.png" alt="Artist" width="200"><br><sub>Artist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_album.png" alt="Album" width="200"><br><sub>Album</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_liked_songs.png" alt="Liked songs" width="200"><br><sub>Liked songs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_playlist.png" alt="Playlist" width="200"><br><sub>Playlist</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_song_menu.png" alt="Song menu" width="200"><br><sub>Song menu</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_add_songs.png" alt="Add songs" width="200"><br><sub>Add songs</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_now_playing.png" alt="Now playing" width="200"><br><sub>Now playing</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_lyrics.png" alt="Lyrics" width="200"><br><sub>Lyrics</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_queue.png" alt="Queue" width="200"><br><sub>Queue</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_equalizer.png" alt="Equalizer" width="200"><br><sub>Equalizer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_replay.png" alt="Replay" width="200"><br><sub>Replay</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_history.png" alt="History" width="200"><br><sub>History</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_home_light.png" alt="Home light" width="200"><br><sub>Home light</sub></td></tr>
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
  domain/        playback, playlists, recommendations, replay, equalizer
  data/          JSON mappers and seeds
  presentation/  cubits (player, preferences), pages, widgets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.yours.com/v1
```

| Collection | Fields |
|---|---|
| `/artists` | id, name, genre, home, bio, listeners, color, isFollowed |
| `/albums` | id, title, artistId, artist, genre, releasedAt, color, motif, note, isSaved |
| `/tracks` | id, title, artist, artistId, album, albumId, number, genre, color, motif, seconds, bpm, energy (0 to 1), lyrics[] {ms, text}, isLiked |
| `/playlists` | id, name, description, trackIds[] |
| `/plays` | id, trackId, at |

Authentication uses `/auth/login`, `/auth/register`, `/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

Unit tests cover shuffle and restore, repeat modes, crossfade, the sleep timer, queue editing, radio,
mixes, replay ranges and the equalizer. Flow tests cover playing an album, and creating, deleting and
restoring a playlist. Every screen is also rendered at 390x844 and 360x640.

## Limitations

- There is no audio. A clock advances playback, so queue, lyrics and statistics behave as they would with
  sound. Crossfade starts the next song early, and the equalizer stores its curve without filtering sound.
- Artists, songs and lyrics are fictional and come from an in-memory mock server.
- New releases appear in the app; there are no push notifications.
