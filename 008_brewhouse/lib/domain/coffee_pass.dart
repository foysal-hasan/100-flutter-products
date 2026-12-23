import 'package:brewhouse/core/core.dart' show DateOnly, Entity;

import 'drink_config.dart';
import 'menu_item.dart';
import 'pickup_order.dart';

/// A prepaid month with one drink per day.
enum PassPlan {
  filter(
    'Filter Club',
    'One filter coffee a day, any size',
    2400,
    'Filter',
    600,
  ),
  everyday(
    'Everyday Pass',
    r'One drink of your choice a day, up to $5.50',
    5900,
    null,
    550,
  );

  const PassPlan(
    this.title,
    this.detail,
    this.price,
    this.category,
    this.coverage,
  );

  final String title;
  final String detail;
  final int price;

  /// Limits the pass to one category.
  final String? category;

  /// Most cents covered per day.
  final int coverage;

  static const days = 30;

  bool covers(MenuItem item) =>
      item.isDrink && (category == null || item.category == category);
}

class CoffeePass extends Entity {
  const CoffeePass({
    required this.id,
    required this.plan,
    required this.startsAt,
  });

  @override
  final String id;
  final PassPlan plan;

  /// Midnight of the first day.
  final DateTime startsAt;

  /// Midnight after the last day.
  DateTime get endsAt =>
      DateTime(startsAt.year, startsAt.month, startsAt.day + PassPlan.days);

  bool isActiveAt(DateTime now) =>
      !now.isBefore(startsAt) && now.isBefore(endsAt);

  int daysLeftAt(DateTime now) => endsAt.isBefore(now)
      ? 0
      : (endsAt.difference(now.dateOnly).inHours / 24).round();

  bool usedOn(DateTime day, Iterable<PickupOrder> orders) => orders.any(
    (o) => o.usedPass && o.cancelledAt == null && o.pickupAt.isSameDay(day),
  );

  /// Cents taken off [bag] when collected on [day]: the best eligible cup up
  /// to the plan's coverage, once per day.
  int discountFor(
    List<BagLine> bag,
    DateTime day,
    Iterable<PickupOrder> orders,
  ) {
    if (!isActiveAt(day) || usedOn(day, orders)) return 0;
    return bag
        .where((l) => plan.covers(l.item))
        .fold(0, (best, l) => l.unitPrice > best ? l.unitPrice : best)
        .clamp(0, plan.coverage);
  }

  /// Worth of the drinks taken so far compared with the price.
  int savedWith(Iterable<PickupOrder> orders) => orders
      .where(
        (o) =>
            o.cancelledAt == null &&
            !o.pickupAt.isBefore(startsAt) &&
            o.pickupAt.isBefore(endsAt),
      )
      .fold(0, (sum, o) => sum + o.passDiscount);

  @override
  List<Object?> get props => [id, plan, startsAt];
}
