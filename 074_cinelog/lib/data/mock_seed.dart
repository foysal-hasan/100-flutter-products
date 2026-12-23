import 'package:cinelog/core/core.dart';

import 'seeds/diary_seed.dart';
import 'seeds/film_seed.dart';

/// Initial contents of the mock backend. Every film and person is fictional.
final MockSeed mockSeed = {
  'films': filmSeed,
  'viewings': viewingSeed,
  'lists': listSeed,
  'members': memberSeed,
  'reviews': reviewSeed,
};
