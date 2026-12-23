import 'package:tickerly/core/core.dart';

import 'money.dart';

enum OrderSide {
  buy('Buy'),
  sell('Sell');

  const OrderSide(this.label);

  final String label;
}

enum OrderType {
  market('Market', 'Fills right away at the current price.'),
  limit('Limit', 'Fills at your price or better.'),
  stop('Stop', 'Turns into a market order once the price is reached.');

  const OrderType(this.label, this.help);

  final String label;
  final String help;
}

enum OrderStatus {
  open('Open'),
  filled('Filled'),
  cancelled('Cancelled'),
  expired('Expired'),
  rejected('Rejected');

  const OrderStatus(this.label);

  final String label;
}

class Order extends Entity {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.shares,
    required this.placedAt,
    this.type = OrderType.market,
    this.status = OrderStatus.open,
    this.triggerPrice,
    this.price,
    this.closedAt,
    this.expiresAt,
    this.note = '',
  });

  @override
  final String id;
  final String symbol;
  final OrderSide side;
  final OrderType type;
  final OrderStatus status;
  final int shares;
  final DateTime placedAt;

  /// Limit or stop price. Null for market orders.
  final double? triggerPrice;

  /// Price per share it filled at.
  final double? price;

  /// When it filled, expired or was cancelled.
  final DateTime? closedAt;

  /// End of a day order. Null keeps it open until cancelled.
  final DateTime? expiresAt;

  /// Why the user made this trade.
  final String note;

  bool get isOpen => status == OrderStatus.open;
  bool get isFilled => status == OrderStatus.filled;
  bool get isBuy => side == OrderSide.buy;

  double get total => cents(shares * (price ?? triggerPrice ?? 0));

  /// Whether the order executes at a market price of [current].
  bool triggersAt(double current) => switch ((type, side)) {
    (OrderType.market, _) => true,
    (OrderType.limit, OrderSide.buy) => current <= triggerPrice!,
    (OrderType.limit, OrderSide.sell) => current >= triggerPrice!,
    (OrderType.stop, OrderSide.buy) => current >= triggerPrice!,
    (OrderType.stop, OrderSide.sell) => current <= triggerPrice!,
  };

  bool hasExpired(DateTime now) => expiresAt != null && now.isAfter(expiresAt!);

  Order filled(double price, DateTime at) =>
      _copy(status: OrderStatus.filled, price: cents(price), closedAt: at);

  Order closed(OrderStatus status, DateTime at) =>
      _copy(status: status, closedAt: at);

  Order withNote(String note) => _copy(note: note);

  Order _copy({
    OrderStatus? status,
    double? price,
    DateTime? closedAt,
    String? note,
  }) => Order(
    id: id,
    symbol: symbol,
    side: side,
    type: type,
    status: status ?? this.status,
    shares: shares,
    placedAt: placedAt,
    triggerPrice: triggerPrice,
    price: price ?? this.price,
    closedAt: closedAt ?? this.closedAt,
    expiresAt: expiresAt,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    type,
    status,
    shares,
    placedAt,
    triggerPrice,
    price,
    closedAt,
    expiresAt,
    note,
  ];
}
