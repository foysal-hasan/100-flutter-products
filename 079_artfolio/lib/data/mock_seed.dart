import 'package:artfolio/core/core.dart';

import 'seed_artworks.dart';
import 'seed_community.dart';

/// Initial contents of the mock backend. Dates are relative to first launch.
final MockSeed mockSeed = {
  'artworks': seedArtworks,
  'artists': seedArtists,
  'likes': seedLikes,
  'follows': seedFollows,
  'comments': seedComments,
  'folios': seedFolios,
  'palettes': seedPalettes,
  'exhibitions': seedExhibitions,
  'challenges': seedChallenges,
  'orders': seedOrders,
};
