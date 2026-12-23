import 'package:brewhouse/core/core.dart' show Entity, Equatable;

import 'drink_config.dart';

enum OrderStage {
  received('Order received'),
  brewing('Brewing now'),
  ready('Ready to collect'),
  collected('Collected'),
  cancelled('Cancelled');

  const OrderStage(this.label);

  final String label;

  bool get isActive => index < collected.index;
}

enum PaymentMethod {
  wallet('Brew card'),
  counter('Pay at the counter');

  const PaymentMethod(this.label);

  final String label;
}

/// Snapshot of a bag line at the time of ordering.
class OrderLine extends Equatable {
  const OrderLine({
    required this.itemId,
    required this.name,
    required this.summary,
    required this.isDrink,
    required this.config,
    required this.quantity,
    required this.total,
    required this.caffeine,
  });

  factory OrderLine.from(BagLine line) => OrderLine(
    itemId: line.item.id,
    name: line.item.name,
    summary: line.summary,
    isDrink: line.item.isDrink,
    config: line.config,
    quantity: line.quantity,
    total: line.total,
    caffeine: line.caffeine,
  );

  final String itemId;
  final String name;
  final String summary;
  final bool isDrink;
  final DrinkConfig config;
  final int quantity;

  /// Cents for the whole line.
  final int total;

  /// Milligrams per cup.
  final int caffeine;

  @override
  List<Object?> get props => [
    itemId,
    name,
    summary,
    isDrink,
    config,
    quantity,
    total,
    caffeine,
  ];
}

class PickupOrder extends Entity {
  const PickupOrder({
    required this.id,
    required this.code,
    required this.lines,
    required this.subtotal,
    required this.rewardDiscount,
    required this.passDiscount,
    required this.payment,
    required this.storeId,
    required this.storeName,
    required this.placedAt,
    required this.pickupAt,
    required this.prepMinutes,
    this.collectedAt,
    this.cancelledAt,
  });

  /// Uncollected orders count as collected after this long.
  static const collectWindow = Duration(hours: 2);

  @override
  final String id;

  /// Shown to the barista, for example `B-118`.
  final String code;
  final List<OrderLine> lines;
  final int subtotal;

  /// Cents taken off by a stamp reward and by a coffee pass.
  final int rewardDiscount;
  final int passDiscount;
  final PaymentMethod payment;
  final String storeId;
  final String storeName;
  final DateTime placedAt;
  final DateTime pickupAt;
  final int prepMinutes;
  final DateTime? collectedAt;
  final DateTime? cancelledAt;

  int get total => subtotal - rewardDiscount - passDiscount;
  int get cups =>
      lines.where((l) => l.isDrink).fold(0, (sum, l) => sum + l.quantity);
  bool get usedReward => rewardDiscount > 0;
  bool get usedPass => passDiscount > 0;

  DateTime get brewingAt => pickupAt.subtract(Duration(minutes: prepMinutes));

  OrderStage stageAt(DateTime now) {
    if (cancelledAt != null) return OrderStage.cancelled;
    if (collectedAt != null || now.isAfter(pickupAt.add(collectWindow))) {
      return OrderStage.collected;
    }
    if (!now.isBefore(pickupAt)) return OrderStage.ready;
    // Give the customer a minute to change their mind.
    final starts = brewingAt.isAfter(placedAt.add(cancelGrace))
        ? brewingAt
        : placedAt.add(cancelGrace);
    return now.isBefore(starts) ? OrderStage.received : OrderStage.brewing;
  }

  static const cancelGrace = Duration(minutes: 1);

  bool canCancelAt(DateTime now) => stageAt(now) == OrderStage.received;

  /// 0 when placed, 1 when ready.
  double progressAt(DateTime now) {
    final whole = pickupAt.difference(placedAt).inSeconds;
    return whole <= 0
        ? 1
        : (now.difference(placedAt).inSeconds / whole).clamp(0.0, 1.0);
  }

  PickupOrder copyWith({DateTime? collectedAt, DateTime? cancelledAt}) =>
      PickupOrder(
        id: id,
        code: code,
        lines: lines,
        subtotal: subtotal,
        rewardDiscount: rewardDiscount,
        passDiscount: passDiscount,
        payment: payment,
        storeId: storeId,
        storeName: storeName,
        placedAt: placedAt,
        pickupAt: pickupAt,
        prepMinutes: prepMinutes,
        collectedAt: collectedAt ?? this.collectedAt,
        cancelledAt: cancelledAt ?? this.cancelledAt,
      );

  @override
  List<Object?> get props => [
    id,
    code,
    lines,
    subtotal,
    rewardDiscount,
    passDiscount,
    payment,
    storeId,
    storeName,
    placedAt,
    pickupAt,
    prepMinutes,
    collectedAt,
    cancelledAt,
  ];
}
