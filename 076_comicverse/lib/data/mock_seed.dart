import 'package:comicverse/core/core.dart';

import 'seed_library.dart';
import 'seed_series.dart';

/// Initial contents of the mock backend. Dates are relative to first launch.
final MockSeed mockSeed = {
  'series': seedSeries,
  'copies': seedCopies,
  'progress': seedProgress,
  'boxes': seedBoxes,
  'lists': seedLists,
  'orders': seedOrders,
};
