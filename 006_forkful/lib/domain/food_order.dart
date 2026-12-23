import 'package:forkful/core/core.dart' show Entity, Equatable;

enum OrderStage {
  scheduled('Scheduled', 'We will start on time for your slot'),
  confirmed('Order confirmed', 'The restaurant has your order'),
  preparing('In the kitchen', 'Your food is being cooked'),
  onTheWay('On the way', 'Your rider has picked it up'),
  delivered('Delivered', 'Enjoy your meal'),
  cancelled('Cancelled', 'You were refunded in full');

  const OrderStage(this.label, this.detail);

  final String label;
  final String detail;

  bool get isActive => this != delivered && this != cancelled;
}

class OrderItem extends Equatable {
  const OrderItem({
    required this.dishId,
    required this.name,
    required this.quantity,
    required this.total,
    this.art = 'plate',
    this.optionIds = const [],
    this.optionNames = const [],
    this.note = '',
  });

  final String dishId;
  final String name;
  final String art;
  final int quantity;

  /// Cents for the whole line.
  final int total;
  final List<String> optionIds;
  final List<String> optionNames;
  final String note;

  @override
  List<Object?> get props => [
    dishId,
    name,
    art,
    quantity,
    total,
    optionIds,
    optionNames,
    note,
  ];
}

class FoodOrder extends Entity {
  const FoodOrder({
    required this.id,
    required this.number,
    required this.restaurantId,
    required this.restaurantName,
    required this.cuisine,
    required this.color,
    required this.items,
    required this.subtotal,
    required this.delivery,
    required this.service,
    required this.discount,
    required this.tip,
    required this.address,
    required this.payment,
    required this.placedAt,
    required this.minutes,
    this.instructions = '',
    this.pickup = false,
    this.voucherId,
    this.scheduledFor,
    this.cancelledAt,
    this.issue,
    this.refunded = 0,
  });

  @override
  final String id;

  /// Human-readable reference.
  final String number;
  final String restaurantId;
  final String restaurantName;
  final String cuisine;
  final int color;
  final List<OrderItem> items;
  final int subtotal;
  final int delivery;
  final int service;
  final int discount;
  final int tip;
  final String address;
  final String instructions;
  final String payment;
  final bool pickup;
  final String? voucherId;
  final DateTime placedAt;

  /// Estimated minutes from kitchen start to the door.
  final int minutes;
  final DateTime? scheduledFor;
  final DateTime? cancelledAt;

  /// Reported problem, and what was paid back for it in cents.
  final String? issue;
  final int refunded;

  int get total => subtotal + delivery + service - discount + tip;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  /// Demo orders run faster than real life so tracking can be experienced.
  static const demoSpeed = 12;
  static const _kitchenAt = 0.15;
  static const _riderAt = 0.5;

  Duration get _length => Duration(seconds: minutes * 60 ~/ demoSpeed);

  DateTime get startsAt => scheduledFor?.subtract(_length) ?? placedAt;
  DateTime get deliveredAt => startsAt.add(_length);

  double _progress(DateTime now) =>
      now.difference(startsAt).inMilliseconds / _length.inMilliseconds;

  OrderStage stageAt(DateTime now) {
    if (cancelledAt != null) return OrderStage.cancelled;
    final p = _progress(now);
    if (p < 0) return OrderStage.scheduled;
    if (p < _kitchenAt) return OrderStage.confirmed;
    if (p < _riderAt) return OrderStage.preparing;
    return p < 1 ? OrderStage.onTheWay : OrderStage.delivered;
  }

  String labelFor(OrderStage stage) => switch (stage) {
    OrderStage.onTheWay when pickup => 'Ready to collect',
    OrderStage.delivered when pickup => 'Collected',
    _ => stage.label,
  };

  String detailFor(OrderStage stage) => switch (stage) {
    OrderStage.onTheWay when pickup => 'Show your order number at the counter',
    _ => stage.detail,
  };

  /// Rider position along the route, 0 to 1.
  double riderProgressAt(DateTime now) =>
      ((_progress(now) - _riderAt) / (1 - _riderAt)).clamp(0.0, 1.0);

  /// Minutes until arrival, in delivery time.
  int minutesLeftAt(DateTime now) =>
      ((1 - _progress(now)).clamp(0.0, 1.0) * minutes).ceil();

  /// Free cancellation ends when the kitchen starts cooking.
  bool canCancelAt(DateTime now) => switch (stageAt(now)) {
    OrderStage.scheduled || OrderStage.confirmed => true,
    _ => false,
  };

  static const issueWindow = Duration(days: 7);

  bool canReportAt(DateTime now) =>
      issue == null &&
      stageAt(now) == OrderStage.delivered &&
      now.difference(deliveredAt) <= issueWindow;

  /// Refund for the affected [lines]: their price less the same share of any
  /// discount, never above what was paid for food.
  int refundFor(Iterable<OrderItem> lines) {
    if (subtotal == 0) return 0;
    final affected = lines.fold(0, (sum, i) => sum + i.total);
    final share = affected - (discount * affected / subtotal).round();
    return share.clamp(0, subtotal);
  }

  FoodOrder copyWith({DateTime? cancelledAt, String? issue, int? refunded}) =>
      FoodOrder(
        id: id,
        number: number,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        cuisine: cuisine,
        color: color,
        items: items,
        subtotal: subtotal,
        delivery: delivery,
        service: service,
        discount: discount,
        tip: tip,
        address: address,
        instructions: instructions,
        payment: payment,
        pickup: pickup,
        voucherId: voucherId,
        placedAt: placedAt,
        minutes: minutes,
        scheduledFor: scheduledFor,
        cancelledAt: cancelledAt ?? this.cancelledAt,
        issue: issue ?? this.issue,
        refunded: refunded ?? this.refunded,
      );

  @override
  List<Object?> get props => [
    id,
    number,
    restaurantId,
    restaurantName,
    cuisine,
    color,
    items,
    subtotal,
    delivery,
    service,
    discount,
    tip,
    address,
    instructions,
    payment,
    pickup,
    voucherId,
    placedAt,
    minutes,
    scheduledFor,
    cancelledAt,
    issue,
    refunded,
  ];
}
