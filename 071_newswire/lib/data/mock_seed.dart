import 'package:newswire/core/core.dart';

import 'seeds/desk_seed.dart';
import 'seeds/features_seed.dart';
import 'seeds/news_seed.dart';
import 'seeds/reader_seed.dart';

/// Initial contents of the mock backend. Every person and event is fictional.
final MockSeed mockSeed = {
  'articles': [...newsSeed, ...featuresSeed],
  'reporters': reporterSeed,
  'liveStories': liveSeed,
  'follows': followSeed,
  'readings': readingSeed,
  'readingLists': readingListSeed,
  'highlights': highlightSeed,
  'comments': commentSeed,
  'keywordAlerts': keywordSeed,
};
