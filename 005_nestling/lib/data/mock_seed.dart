import 'package:nestling/core/core.dart';

import 'seed/furniture_seed.dart';
import 'seed/home_seed.dart';

/// Records the mock backend starts with. Dates are relative to first launch.
final MockSeed mockSeed = {
  'furniture': furnitureSeed,
  'room_plans': roomPlanSeed,
  'home_access': [
    {'id': 'me', 'doorCm': 80, 'stairsCm': 95, 'floor': 3, 'lift': false},
  ],
  'saved': [
    {'id': 'f4'},
    {'id': 'f8'},
    {'id': 'f15'},
  ],
  'cart': <Json>[],
  'delivery_calendar': deliveryCalendarSeed,
  'orders': orderSeed,
  'sample_boxes': sampleBoxSeed,
  'assembly_progress': [
    {
      'id': 'NS-40733_f12-oak',
      'done': [0, 1, 2],
    },
  ],
  'part_requests': partRequestSeed,
  'addresses': addressSeed,
};
