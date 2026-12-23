import 'package:stockroom/core/core.dart';

class Supplier extends Entity {
  const Supplier({
    required this.id,
    required this.name,
    required this.contact,
    required this.email,
    required this.phone,
    required this.leadDays,
    this.minimumOrder = 0,
  });

  @override
  final String id;
  final String name;
  final String contact;
  final String email;
  final String phone;

  /// Usual days between order and delivery.
  final int leadDays;
  final double minimumOrder;

  @override
  List<Object?> get props => [
    id,
    name,
    contact,
    email,
    phone,
    leadDays,
    minimumOrder,
  ];
}

enum OrderStatus {
  draft('Draft'),
  ordered('Ordered'),
  partial('Partly received'),
  received('Received'),
  cancelled('Cancelled');

  const OrderStatus(this.label);

  final String label;
}

class OrderLine extends Equatable {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.ordered,
    required this.unitCost,
    this.received = 0,
  });

  final String productId;
  final String name;
  final int ordered;
  final int received;
  final double unitCost;

  int get outstanding => ordered - received;
  double get total => (ordered * unitCost * 100).round() / 100;

  OrderLine copyWith({int? ordered, int? received}) => OrderLine(
    productId: productId,
    name: name,
    ordered: ordered ?? this.ordered,
    received: received ?? this.received,
    unitCost: unitCost,
  );

  @override
  List<Object?> get props => [productId, name, ordered, received, unitCost];
}

class PurchaseOrder extends Entity {
  const PurchaseOrder({
    required this.id,
    required this.number,
    required this.supplierId,
    required this.locationId,
    required this.lines,
    required this.createdAt,
    required this.expected,
    this.status = OrderStatus.draft,
  });

  @override
  final String id;
  final String number;
  final String supplierId;

  /// Where the goods arrive.
  final String locationId;
  final List<OrderLine> lines;
  final DateTime createdAt;
  final DateTime expected;
  final OrderStatus status;

  double get total => lines.fold(0, (sum, l) => sum + l.total);
  int get orderedUnits => lines.fold(0, (sum, l) => sum + l.ordered);
  int get receivedUnits => lines.fold(0, (sum, l) => sum + l.received);
  double get progress => orderedUnits == 0 ? 0 : receivedUnits / orderedUnits;

  bool get isOpen =>
      status == OrderStatus.ordered || status == OrderStatus.partial;
  bool get isEditable => status == OrderStatus.draft;

  /// Goods that arrived cannot be cancelled away.
  bool get canCancel =>
      status == OrderStatus.draft || status == OrderStatus.ordered;

  bool isLate(DateTime now) =>
      isOpen && expected.dateOnly.isBefore(now.dateOnly);

  /// Adds deliveries per product id. Throws when more arrives than is
  /// outstanding, a count is negative, or the order is not open.
  PurchaseOrder receive(Map<String, int> units) {
    if (!isOpen) throw StateError('Order is not open');
    final next = [
      for (final line in lines)
        () {
          final count = units[line.productId] ?? 0;
          if (count < 0 || count > line.outstanding) {
            throw ArgumentError.value(count, line.name);
          }
          return line.copyWith(received: line.received + count);
        }(),
    ];
    final done = next.every((l) => l.outstanding == 0);
    final any = next.any((l) => l.received > 0);
    return copyWith(
      lines: next,
      status: done
          ? OrderStatus.received
          : any
          ? OrderStatus.partial
          : OrderStatus.ordered,
    );
  }

  PurchaseOrder copyWith({
    List<OrderLine>? lines,
    OrderStatus? status,
    DateTime? expected,
    String? locationId,
  }) => PurchaseOrder(
    id: id,
    number: number,
    supplierId: supplierId,
    locationId: locationId ?? this.locationId,
    lines: lines ?? this.lines,
    createdAt: createdAt,
    expected: expected ?? this.expected,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    supplierId,
    locationId,
    lines,
    createdAt,
    expected,
    status,
  ];
}

/// Next number in a sequence such as `PO-1042`.
String nextNumber(Iterable<String> numbers, String prefix, {int start = 1000}) {
  final last = numbers.fold<int>(start, (max, number) {
    final value = int.tryParse(number.replaceAll(RegExp(r'\D'), '')) ?? 0;
    return value > max ? value : max;
  });
  return '$prefix-${last + 1}';
}
