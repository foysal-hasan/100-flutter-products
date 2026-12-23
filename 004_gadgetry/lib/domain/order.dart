import 'package:gadgetry/core/core.dart';

import 'cart.dart';
import 'gadget.dart';

enum OrderStage {
  placed('Ordered', Duration.zero),
  prepared('Tested and packed', Duration(hours: 4)),
  shipped('Shipped', Duration(hours: 18)),
  delivered('Delivered', Duration(hours: 44));

  const OrderStage(this.label, this.after);

  final String label;

  /// Time from ordering until this stage.
  final Duration after;
}

class Order extends Entity {
  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.discount,
    required this.shipping,
    required this.credit,
    required this.recipient,
    required this.address,
    this.months = 1,
    this.tradeInId,
    this.cancelledAt,
    this.returnedLineIds = const [],
    this.priceMatches = const {},
  });

  static const returnPeriod = Duration(days: 30);
  static const priceMatchPeriod = Duration(days: 30);

  @override
  final String id;
  final DateTime placedAt;
  final List<CartLine> lines;
  final double discount;
  final double shipping;

  /// Paid with a trade-in.
  final double credit;
  final String recipient;
  final String address;

  /// Number of monthly payments; one means paid at once.
  final int months;
  final String? tradeInId;
  final DateTime? cancelledAt;
  final List<String> returnedLineIds;

  /// Refunded price differences by line id.
  final Map<String, double> priceMatches;

  double get subtotal =>
      toCents(lines.fold<double>(0, (sum, line) => sum + line.total));

  double get total => toCents(subtotal - discount + shipping - credit);

  bool get isCancelled => cancelledAt != null;

  DateTime reachedAt(OrderStage stage) => placedAt.add(stage.after);

  DateTime get deliveredAt => reachedAt(OrderStage.delivered);

  OrderStage stageAt(DateTime now) => OrderStage.values.lastWhere(
    (s) => !(cancelledAt ?? now).isBefore(reachedAt(s)),
    orElse: () => .placed,
  );

  bool isDeliveredAt(DateTime now) =>
      !isCancelled && !now.isBefore(deliveredAt);

  /// Orders can be cancelled until they are packed.
  bool canCancel(DateTime now) =>
      !isCancelled && stageAt(now) == OrderStage.placed;

  DateTime get returnBefore => deliveredAt.add(returnPeriod);

  bool canReturn(CartLine line, DateTime now) =>
      isDeliveredAt(now) &&
      now.isBefore(returnBefore) &&
      !returnedLineIds.contains(line.id);

  double _discountOn(CartLine line) {
    final products = lines.fold<double>(
      0,
      (sum, l) => sum + l.unitPrice * l.quantity,
    );
    return products == 0
        ? 0
        : discount * line.unitPrice * line.quantity / products;
  }

  /// Refund for [line] minus its share of the discount and earlier matches.
  double refundFor(CartLine line) =>
      toCents(line.total - _discountOn(line) - (priceMatches[line.id] ?? 0));

  /// Money back when [gadget] became cheaper within 30 days of the order, or
  /// null when there is nothing to match. Each line is matched once.
  double? priceMatchFor(CartLine line, Gadget? gadget, DateTime now) {
    if (gadget == null ||
        isCancelled ||
        priceMatches.containsKey(line.id) ||
        returnedLineIds.contains(line.id) ||
        !now.isBefore(placedAt.add(priceMatchPeriod))) {
      return null;
    }
    final difference = gadget.priceOn(placedAt) - gadget.price;
    final paidLess = _discountOn(line) / line.quantity;
    final amount = toCents((difference - paidLess) * line.quantity);
    return amount > 0 ? amount : null;
  }

  Order copyWith({
    DateTime? cancelledAt,
    List<String>? returnedLineIds,
    Map<String, double>? priceMatches,
  }) => Order(
    id: id,
    placedAt: placedAt,
    lines: lines,
    discount: discount,
    shipping: shipping,
    credit: credit,
    recipient: recipient,
    address: address,
    months: months,
    tradeInId: tradeInId,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    returnedLineIds: returnedLineIds ?? this.returnedLineIds,
    priceMatches: priceMatches ?? this.priceMatches,
  );

  @override
  List<Object?> get props => [
    id,
    placedAt,
    lines,
    discount,
    shipping,
    credit,
    recipient,
    address,
    months,
    tradeInId,
    cancelledAt,
    returnedLineIds,
    priceMatches,
  ];
}
