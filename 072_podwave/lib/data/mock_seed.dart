import 'package:podwave/core/core.dart';

import 'seeds/episode_seed.dart';
import 'seeds/listener_seed.dart';
import 'seeds/show_seed.dart';

/// Initial contents of the mock backend. Every show and person is fictional.
final MockSeed mockSeed = {
  'shows': showSeed,
  'episodes': episodeSeed,
  'showSettings': showSettingsSeed,
  'episodeStates': episodeStateSeed,
  'sessions': sessionSeed,
  'bookmarks': bookmarkSeed,
  'playlists': playlistSeed,
};
