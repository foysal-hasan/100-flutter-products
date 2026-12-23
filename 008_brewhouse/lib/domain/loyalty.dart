import 'dart:math' as math;

import 'pickup_order.dart';

/// One stamp per paid cup; [stampsPerReward] stamps buy a free drink.
/// Cups covered by a reward or a pass earn nothing, cancelled orders neither.
abstract final class Loyalty {
  static const stampsPerReward = 8;

  static int earned(PickupOrder order) => order.cancelledAt != null
      ? 0
      : math.max(
          0,
          order.cups - (order.usedReward ? 1 : 0) - (order.usedPass ? 1 : 0),
        );

  static int spent(PickupOrder order) =>
      order.cancelledAt == null && order.usedReward ? stampsPerReward : 0;

  static int balance(Iterable<PickupOrder> orders) =>
      math.max(0, orders.fold(0, (sum, o) => sum + earned(o) - spent(o)));

  static bool canRedeem(int balance) => balance >= stampsPerReward;
}
