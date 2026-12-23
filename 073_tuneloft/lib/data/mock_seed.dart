import 'package:tuneloft/core/core.dart';

import 'seeds/catalog_seed.dart';
import 'seeds/listener_seed.dart';

/// Initial contents of the mock backend. Every artist and song is fictional.
final MockSeed mockSeed = {
  'artists': artistSeed,
  'albums': albumSeed,
  'tracks': trackSeed,
  'playlists': playlistSeed,
  'plays': playSeed,
};
