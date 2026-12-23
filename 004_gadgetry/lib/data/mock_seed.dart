import 'package:gadgetry/core/core.dart';

import 'seed/accessory_seed.dart';
import 'seed/customer_seed.dart';
import 'seed/gadget_seed.dart';

/// Records the mock backend starts with. Dates are relative to first launch.
final MockSeed mockSeed = {
  'gadgets': [...gadgetSeed, ...accessorySeed],
  'price_alerts': priceAlertSeed,
  'trade_models': tradeModelSeed,
  'trade_ins': tradeInSeed,
  'cart': <Json>[],
  'orders': orderSeed,
  'devices': deviceSeed,
  'claims': claimSeed,
  'addresses': addressSeed,
};
