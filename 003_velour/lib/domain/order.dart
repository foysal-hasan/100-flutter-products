import 'package:velour/core/core.dart';

import 'bag.dart';

enum OrderKind {
  purchase('Purchase'),
  trial('Try at home');

  const OrderKind(this.label);

  final String label;
}

enum OrderStage {
  placed('Received', Duration.zero),
  prepared('Pressed and wrapped', Duration(hours: 12)),
  shipped('With the courier', Duration(hours: 24)),
  delivered('Delivered', Duration(hours: 48));

  const OrderStage(this.label, this.after);

  final String label;

  /// Time from ordering until this stage.
  final Duration after;
}

enum TrialPhase { onTheWay, deciding, settled }

class Order extends Entity {
  const Order({
    required this.id,
    required this.kind,
    required this.placedAt,
    required this.lines,
    required this.discount,
    required this.shipping,
    required this.recipient,
    required this.address,
    this.cancelledAt,
    this.returnedLineIds = const [],
    this.returnedAt,
  });

  static const trialPeriod = Duration(days: 7);
  static const returnPeriod = Duration(days: 14);

  @override
  final String id;
  final OrderKind kind;
  final DateTime placedAt;
  final List<BagLine> lines;
  final double discount;
  final double shipping;
  final String recipient;
  final String address;
  final DateTime? cancelledAt;

  /// Pieces sent back, from a trial or a purchase.
  final List<String> returnedLineIds;
  final DateTime? returnedAt;

  double get subtotal =>
      toCents(lines.fold<double>(0, (sum, line) => sum + line.total));

  double get total => toCents(subtotal - discount + shipping);

  bool get isCancelled => cancelledAt != null;

  List<BagLine> get kept =>
      lines.where((l) => !returnedLineIds.contains(l.id)).toList();

  DateTime get deliveredAt => placedAt.add(OrderStage.delivered.after);

  OrderStage stageAt(DateTime now) => OrderStage.values.lastWhere(
    (s) => !(cancelledAt ?? now).isBefore(placedAt.add(s.after)),
    orElse: () => .placed,
  );

  bool isDeliveredAt(DateTime now) =>
      !isCancelled && !now.isBefore(deliveredAt);

  /// Orders can be cancelled until they are pressed; tailoring starts at once,
  /// so altered pieces lock the order after two hours.
  bool canCancel(DateTime now) {
    final hasTailoring = lines.any((l) => l.isTailored);
    final limit = hasTailoring
        ? const Duration(hours: 2)
        : OrderStage.prepared.after;
    return !isCancelled && now.isBefore(placedAt.add(limit));
  }

  DateTime get decideBefore => deliveredAt.add(trialPeriod);

  /// A trial settles when the client decides or when time runs out.
  TrialPhase trialPhaseAt(DateTime now) => !isDeliveredAt(now)
      ? TrialPhase.onTheWay
      : returnedAt == null && now.isBefore(decideBefore)
      ? TrialPhase.deciding
      : TrialPhase.settled;

  DateTime get returnBefore => deliveredAt.add(returnPeriod);

  /// Untouched pieces of a delivered purchase, for 14 days and once.
  List<BagLine> returnable(DateTime now) =>
      kind == OrderKind.purchase &&
          isDeliveredAt(now) &&
          returnedAt == null &&
          now.isBefore(returnBefore)
      ? lines.where((l) => !l.isTailored).toList()
      : const [];

  /// Amount for [lineIds] with their share of the discount.
  double valueOf(Iterable<String> lineIds) {
    final garments = lines.fold<double>(0, (sum, l) => sum + l.unitPrice);
    final rate = garments == 0 ? 0.0 : discount / garments;
    return toCents(
      lines
          .where((l) => lineIds.contains(l.id))
          .fold<double>(0, (sum, l) => sum + l.total - l.unitPrice * rate),
    );
  }

  /// What the client owes: everything for purchases, kept pieces for trials.
  double chargedAt(DateTime now) {
    if (isCancelled) return 0;
    if (kind == OrderKind.trial && trialPhaseAt(now) != TrialPhase.settled) {
      return 0;
    }
    final keptValue = valueOf(kept.map((l) => l.id));
    return toCents(keptValue + (kept.isEmpty ? 0 : shipping));
  }

  Order copyWith({
    DateTime? cancelledAt,
    List<String>? returnedLineIds,
    DateTime? returnedAt,
  }) => Order(
    id: id,
    kind: kind,
    placedAt: placedAt,
    lines: lines,
    discount: discount,
    shipping: shipping,
    recipient: recipient,
    address: address,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    returnedLineIds: returnedLineIds ?? this.returnedLineIds,
    returnedAt: returnedAt ?? this.returnedAt,
  );

  @override
  List<Object?> get props => [
    id,
    kind,
    placedAt,
    lines,
    discount,
    shipping,
    recipient,
    address,
    cancelledAt,
    returnedLineIds,
    returnedAt,
  ];
}

/// Why a trial box cannot be ordered, or null when it can.
String? trialProblem(List<BagLine> lines, List<Order> orders, DateTime now) {
  if (lines.length > StorePolicy.trialLimit) {
    return 'A trial box holds up to ${StorePolicy.trialLimit} pieces';
  }
  if (lines.any((l) => l.isTailored)) return 'Tailored pieces cannot be tried';
  final hasOpen = orders.any(
    (o) =>
        o.kind == OrderKind.trial &&
        !o.isCancelled &&
        o.trialPhaseAt(now) != TrialPhase.settled,
  );
  return hasOpen ? 'Settle your current box first' : null;
}
