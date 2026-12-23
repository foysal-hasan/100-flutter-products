import 'package:pageturner/core/core.dart';

import 'seeds/catalog_seed.dart';
import 'seeds/reader_seed.dart';

/// Initial contents of the mock backend. Every book is original demo fiction.
final MockSeed mockSeed = {
  'books': catalogSeed,
  'progress': progressSeed,
  'bookmarks': bookmarkSeed,
  'highlights': highlightSeed,
  'shelves': shelfSeed,
  'words': wordSeed,
  'days': daySeed,
};
