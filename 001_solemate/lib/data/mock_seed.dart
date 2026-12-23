import 'package:solemate/core/core.dart';

import 'seed/commerce_seed.dart';
import 'seed/drop_seed.dart';
import 'seed/review_seed.dart';
import 'seed/sneaker_seed.dart';

/// Records the mock backend starts with. Dates are relative to first launch.
final MockSeed mockSeed = {
  'sneakers': sneakerSeed,
  'reviews': reviewSeed,
  'drops': dropSeed,
  'drop_entries': dropEntrySeed,
  'drop_reminders': [
    {'id': 'd3'},
    {'id': 'd1'},
  ],
  'size_alerts': sizeAlertSeed,
  'saved': savedSeed,
  'fit_profiles': [
    {'id': 'me', 'footLengthCm': 26.5, 'width': 'regular'},
  ],
  'cart': <Json>[],
  'orders': orderSeed,
  'addresses': addressSeed,
};
