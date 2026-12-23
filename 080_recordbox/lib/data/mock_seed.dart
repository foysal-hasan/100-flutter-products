import 'package:recordbox/core/core.dart';

import 'seed_activity.dart';
import 'seed_market.dart';
import 'seed_records.dart';

/// Initial contents of the mock backend. Dates are relative to first launch.
final MockSeed mockSeed = {
  'records': seedRecords,
  'shelves': seedShelves,
  'spins': seedSpins,
  'styli': seedStyli,
  'loans': seedLoans,
  'wants': seedWants,
  'listings': seedListings,
  'sales': seedSales,
};
