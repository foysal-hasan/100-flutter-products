import 'package:nestling/core/core.dart';

import 'cart.dart';
import 'delivery.dart';

enum OrderStage {
  placed('Order received'),
  ready('Ready at the workshop'),
  loaded('Loaded on the van'),
  delivered('At home');

  const OrderStage(this.label);

  final String label;
}

class Order extends Entity {
  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.discount,
    required this.shipping,
    required this.service,
    required this.level,
    required this.deliveryDay,
    required this.window,
    required this.recipient,
    required this.address,
    this.cancelledAt,
    this.returnedLineIds = const [],
  });

  /// Changes are free until this long before the van arrives.
  static const changeNotice = Duration(hours: 48);
  static const returnPeriod = Duration(days: 60);

  @override
  final String id;
  final DateTime placedAt;
  final List<CartLine> lines;
  final double discount;
  final double shipping;

  /// Carrying and assembly.
  final double service;
  final ServiceLevel level;
  final DateTime deliveryDay;
  final DeliveryWindow window;
  final String recipient;
  final String address;
  final DateTime? cancelledAt;
  final List<String> returnedLineIds;

  double get subtotal =>
      toCents(lines.fold<double>(0, (sum, line) => sum + line.total));

  double get total => toCents(subtotal - discount + shipping + service);

  bool get isCancelled => cancelledAt != null;

  DateTime get arrivesAt => DateTime(
    deliveryDay.year,
    deliveryDay.month,
    deliveryDay.day,
    window.start,
  );

  DateTime reachedAt(OrderStage stage) {
    DateTime daysBefore(int days, int hour) => DateTime(
      deliveryDay.year,
      deliveryDay.month,
      deliveryDay.day - days,
      hour,
    );
    final time = switch (stage) {
      OrderStage.placed => placedAt,
      OrderStage.ready => daysBefore(2, 9),
      OrderStage.loaded => daysBefore(1, 18),
      OrderStage.delivered => daysBefore(0, window.end),
    };
    return time.isBefore(placedAt) ? placedAt : time;
  }

  OrderStage stageAt(DateTime now) => OrderStage.values.lastWhere(
    (s) => !(cancelledAt ?? now).isBefore(reachedAt(s)),
    orElse: () => .placed,
  );

  bool isDeliveredAt(DateTime now) =>
      !isCancelled && stageAt(now) == OrderStage.delivered;

  bool canChange(DateTime now) =>
      !isCancelled && arrivesAt.difference(now) >= changeNotice;

  DateTime get returnBefore =>
      reachedAt(OrderStage.delivered).add(returnPeriod);

  bool canReturn(CartLine line, DateTime now) =>
      isDeliveredAt(now) &&
      now.isBefore(returnBefore) &&
      !returnedLineIds.contains(line.id);

  /// Price of [line] minus its share of the discount.
  double refundFor(CartLine line) =>
      toCents(line.total * (subtotal == 0 ? 1 : 1 - discount / subtotal));

  Order copyWith({
    DateTime? deliveryDay,
    DeliveryWindow? window,
    DateTime? cancelledAt,
    List<String>? returnedLineIds,
  }) => Order(
    id: id,
    placedAt: placedAt,
    lines: lines,
    discount: discount,
    shipping: shipping,
    service: service,
    level: level,
    deliveryDay: deliveryDay ?? this.deliveryDay,
    window: window ?? this.window,
    recipient: recipient,
    address: address,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    returnedLineIds: returnedLineIds ?? this.returnedLineIds,
  );

  @override
  List<Object?> get props => [
    id,
    placedAt,
    lines,
    discount,
    shipping,
    service,
    level,
    deliveryDay,
    window,
    recipient,
    address,
    cancelledAt,
    returnedLineIds,
  ];
}
