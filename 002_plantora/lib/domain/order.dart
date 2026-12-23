import 'package:plantora/core/core.dart';

import 'cart.dart';
import 'store_policy.dart';

enum OrderStage {
  placed('Order placed', 'We are picking your plants'),
  packed('Packed', 'Watered, wrapped and boxed'),
  shipped('On its way', 'Travelling overnight'),
  delivered('Delivered', 'Unpack within a few hours');

  const OrderStage(this.label, this.detail);

  final String label;
  final String detail;
}

enum ClaimProblem {
  broken('Broken in transit'),
  cold('Cold or heat damage'),
  wilted('Wilted and not recovering'),
  wrong('Not what I ordered');

  const ClaimProblem(this.label);

  final String label;
}

enum ClaimResolution {
  replacement('Send a new one'),
  refund('Refund me');

  const ClaimResolution(this.label);

  final String label;
}

/// A live-arrival claim for one order line.
class Claim extends Equatable {
  const Claim({
    required this.lineId,
    required this.problem,
    required this.resolution,
    required this.at,
    required this.note,
  });

  final String lineId;
  final ClaimProblem problem;
  final ClaimResolution resolution;
  final DateTime at;
  final String note;

  @override
  List<Object?> get props => [lineId, problem, resolution, at, note];
}

class Order extends Entity {
  const Order({
    required this.id,
    required this.placedAt,
    required this.deliveryDay,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.recipient,
    required this.address,
    this.cancelledAt,
    this.claims = const [],
    this.plantedLineIds = const [],
  });

  @override
  final String id;
  final DateTime placedAt;
  final DateTime deliveryDay;
  final List<CartLine> lines;
  final double subtotal;
  final double discount;
  final double shipping;
  final String recipient;
  final String address;
  final DateTime? cancelledAt;
  final List<Claim> claims;

  /// Lines already moved to the garden.
  final List<String> plantedLineIds;

  double get total => toCents(subtotal - discount + shipping);

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// Packing and dispatch happen the day before delivery.
  DateTime reachedAt(OrderStage stage) {
    DateTime at(int daysBefore, int hour) => DateTime(
      deliveryDay.year,
      deliveryDay.month,
      deliveryDay.day - daysBefore,
      hour,
    );
    final time = switch (stage) {
      OrderStage.placed => placedAt,
      OrderStage.packed => at(1, StorePolicy.cutoffHour),
      OrderStage.shipped => at(1, 18),
      OrderStage.delivered => at(0, 13),
    };
    return time.isBefore(placedAt) ? placedAt : time;
  }

  OrderStage stageAt(DateTime now) {
    final at = cancelledAt ?? now;
    return OrderStage.values.lastWhere(
      (s) => !at.isBefore(reachedAt(s)),
      orElse: () => .placed,
    );
  }

  bool get isCancelled => cancelledAt != null;

  bool isDeliveredAt(DateTime now) =>
      !isCancelled && stageAt(now) == OrderStage.delivered;

  bool canCancel(DateTime now) =>
      !isCancelled && stageAt(now) == OrderStage.placed;

  DateTime get guaranteedUntil =>
      reachedAt(OrderStage.delivered).add(StorePolicy.guarantee);

  Claim? claimFor(String lineId) =>
      claims.where((c) => c.lineId == lineId).firstOrNull;

  /// Plants are covered once, from delivery until the guarantee ends.
  bool canClaim(CartLine line, DateTime now) =>
      line.isPlant &&
      isDeliveredAt(now) &&
      now.isBefore(guaranteedUntil) &&
      claimFor(line.id) == null;

  bool canPlant(CartLine line, DateTime now) =>
      line.isPlant &&
      isDeliveredAt(now) &&
      !plantedLineIds.contains(line.id) &&
      claimFor(line.id) == null;

  /// Refund for [line] with its share of the order discount.
  double refundFor(CartLine line) =>
      toCents(line.total * (subtotal == 0 ? 1 : 1 - discount / subtotal));

  Order copyWith({
    DateTime? cancelledAt,
    List<Claim>? claims,
    List<String>? plantedLineIds,
  }) => Order(
    id: id,
    placedAt: placedAt,
    deliveryDay: deliveryDay,
    lines: lines,
    subtotal: subtotal,
    discount: discount,
    shipping: shipping,
    recipient: recipient,
    address: address,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    claims: claims ?? this.claims,
    plantedLineIds: plantedLineIds ?? this.plantedLineIds,
  );

  @override
  List<Object?> get props => [
    id,
    placedAt,
    deliveryDay,
    lines,
    subtotal,
    discount,
    shipping,
    recipient,
    address,
    cancelledAt,
    claims,
    plantedLineIds,
  ];
}
