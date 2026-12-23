import 'package:solemate/core/core.dart';

import 'cart_line.dart';
import 'store_policy.dart';

enum OrderStage {
  placed('Order placed', 'We have received your order', Duration.zero),
  packed('Packed', 'Checked and boxed at the warehouse', Duration(hours: 6)),
  shipped('Shipped', 'With the courier, on its way', Duration(hours: 24)),
  outForDelivery('Out for delivery', 'Arriving today', Duration(hours: 60)),
  delivered('Delivered', 'Left with the recipient', Duration(hours: 72));

  const OrderStage(this.label, this.detail, this.after);

  final String label;
  final String detail;

  /// Time from purchase until this stage with standard delivery.
  final Duration after;
}

enum OrderStatus {
  active('In progress'),
  delivered('Delivered'),
  cancelled('Cancelled'),
  returned('Returned');

  const OrderStatus(this.label);

  final String label;
}

enum ReturnReason {
  tooSmall('Too small'),
  tooLarge('Too large'),
  notAsPictured('Not as pictured'),
  faulty('Faulty or damaged'),
  changedMind('Changed my mind');

  const ReturnReason(this.label);

  final String label;
}

class ReturnRequest extends Equatable {
  const ReturnRequest({
    required this.lineIds,
    required this.reason,
    required this.requestedAt,
    required this.refund,
  });

  final List<String> lineIds;
  final ReturnReason reason;
  final DateTime requestedAt;
  final double refund;

  @override
  List<Object?> get props => [lineIds, reason, requestedAt, refund];
}

class Order extends Entity {
  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.recipient,
    required this.address,
    this.method = DeliveryMethod.standard,
    this.cancelledAt,
    this.returned,
  });

  @override
  final String id;
  final DateTime placedAt;
  final List<CartLine> lines;
  final double subtotal;
  final double discount;
  final double shipping;
  final String recipient;
  final String address;
  final DeliveryMethod method;
  final DateTime? cancelledAt;
  final ReturnRequest? returned;

  double get total => toCents(subtotal - discount + shipping);

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  DateTime reachedAt(OrderStage stage) => placedAt.add(
    Duration(minutes: (stage.after.inMinutes * method.pace).round()),
  );

  /// Latest stage reached; a cancelled order stops at its last stage.
  OrderStage stageAt(DateTime now) {
    final at = cancelledAt ?? now;
    return OrderStage.values.lastWhere(
      (s) => !at.isBefore(reachedAt(s)),
      orElse: () => .placed,
    );
  }

  OrderStatus statusAt(DateTime now) => cancelledAt != null
      ? OrderStatus.cancelled
      : returned != null
      ? OrderStatus.returned
      : stageAt(now) == OrderStage.delivered
      ? OrderStatus.delivered
      : OrderStatus.active;

  /// Orders can be cancelled until they are packed.
  bool canCancel(DateTime now) =>
      statusAt(now) == OrderStatus.active && stageAt(now) == OrderStage.placed;

  DateTime get returnBefore =>
      reachedAt(OrderStage.delivered).add(StorePolicy.returnWindow);

  bool canReturn(DateTime now) =>
      statusAt(now) == OrderStatus.delivered && now.isBefore(returnBefore);

  /// Refund for [lineIds] after spreading the order discount over its regular
  /// lines. Delivery is refunded when everything comes back.
  double refundFor(Iterable<String> lineIds) {
    final ids = lineIds.toSet();
    if (ids.isEmpty) return 0;
    if (lines.every((line) => ids.contains(line.id))) return total;
    final discounted = lines
        .where((l) => l.dropId == null)
        .fold<double>(0, (sum, line) => sum + line.total);
    final rate = discounted == 0 ? 0.0 : discount / discounted;
    return toCents(
      lines
          .where((line) => ids.contains(line.id))
          .fold<double>(
            0,
            (sum, line) =>
                sum + line.total * (line.dropId == null ? 1 - rate : 1),
          ),
    );
  }

  Order cancelled(DateTime at) => _with(cancelledAt: at);

  Order withReturn(ReturnRequest request) => _with(returned: request);

  Order _with({DateTime? cancelledAt, ReturnRequest? returned}) => Order(
    id: id,
    placedAt: placedAt,
    lines: lines,
    subtotal: subtotal,
    discount: discount,
    shipping: shipping,
    recipient: recipient,
    address: address,
    method: method,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    returned: returned ?? this.returned,
  );

  @override
  List<Object?> get props => [
    id,
    placedAt,
    lines,
    subtotal,
    discount,
    shipping,
    recipient,
    address,
    method,
    cancelledAt,
    returned,
  ];
}
