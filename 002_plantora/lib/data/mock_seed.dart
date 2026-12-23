import 'package:plantora/core/core.dart';

import 'seed/garden_seed.dart';
import 'seed/order_seed.dart';
import 'seed/plant_seed.dart';
import 'seed/supply_seed.dart';

/// Records the mock backend starts with. Dates are relative to first launch.
final MockSeed mockSeed = {
  'plants': plantSeed,
  'supplies': supplySeed,
  'spaces': spaceSeed,
  'garden': gardenSeed,
  'care_events': careEventSeed,
  'journal': journalSeed,
  'cart': <Json>[],
  'saved': [
    {'id': 'pl3'},
    {'id': 'pl6'},
    {'id': 'pl13'},
  ],
  'orders': orderSeed,
  'addresses': addressSeed,
};
