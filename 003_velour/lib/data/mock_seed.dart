import 'package:velour/core/core.dart';

import 'seed/client_seed.dart';
import 'seed/garment_seed.dart';
import 'seed/salon_seed.dart';

/// Records the mock backend starts with. Dates are relative to first launch.
final MockSeed mockSeed = {
  'garments': garmentSeed,
  'measurements': [
    {'id': 'me', 'bust': 86, 'waist': 68, 'hip': 95, 'shoe': 39},
  ],
  'bag': <Json>[],
  'saved': [
    {'id': 'g10'},
    {'id': 'g2'},
    {'id': 'g16'},
  ],
  'orders': orderSeed,
  'looks': lookSeed,
  'planned_looks': plannedLookSeed,
  'wears': wearSeed,
  'stylists': stylistSeed,
  'appointments': appointmentSeed,
  'addresses': addressSeed,
};
