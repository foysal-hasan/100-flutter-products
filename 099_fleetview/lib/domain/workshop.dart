import 'package:fleetview/core/core.dart';

import 'vehicle.dart';

enum OrderStatus {
  open('To plan', Color(0xFF0284C7)),
  scheduled('Scheduled', Color(0xFFD97706)),
  working('In progress', Color(0xFFEA580C)),
  done('Done', Color(0xFF16A34A));

  const OrderStatus(this.label, this.color);

  final String label;
  final Color color;
}

class CostLine extends Equatable {
  const CostLine(this.label, this.cents, {this.isLabour = false});

  final String label;
  final int cents;
  final bool isLabour;

  @override
  List<Object?> get props => [label, cents, isLabour];
}

class WorkOrder extends Entity {
  const WorkOrder({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.createdAt,
    this.isService = false,
    this.grounds = false,
    this.status = OrderStatus.open,
    this.note = '',
    this.lines = const [],
    this.approvedBy = '',
    this.dueOn,
    this.doneAt,
  });

  /// Order number.
  @override
  final String id;
  final String vehicleId;
  final String title;
  final DateTime createdAt;

  /// Finishing a service restarts the vehicle's interval.
  final bool isService;

  /// The vehicle must not drive until this is done.
  final bool grounds;
  final OrderStatus status;
  final String note;
  final List<CostLine> lines;
  final String approvedBy;
  final DateTime? dueOn;
  final DateTime? doneAt;

  int get total => lines.fold(0, (sum, l) => sum + l.cents);
  bool get isOpen => status != OrderStatus.done;

  bool needsApproval(int limitCents) =>
      isOpen && approvedBy.isEmpty && total > limitCents;

  WorkOrder copyWith({
    OrderStatus? status,
    List<CostLine>? lines,
    String? approvedBy,
    DateTime? dueOn,
    DateTime? doneAt,
  }) => WorkOrder(
    id: id,
    vehicleId: vehicleId,
    title: title,
    createdAt: createdAt,
    isService: isService,
    grounds: grounds,
    status: status ?? this.status,
    note: note,
    lines: lines ?? this.lines,
    approvedBy: approvedBy ?? this.approvedBy,
    dueOn: dueOn ?? this.dueOn,
    doneAt: doneAt ?? this.doneAt,
  );

  /// Changed costs need a fresh approval.
  WorkOrder withLines(List<CostLine> next) => WorkOrder(
    id: id,
    vehicleId: vehicleId,
    title: title,
    createdAt: createdAt,
    isService: isService,
    grounds: grounds,
    status: status,
    note: note,
    lines: next,
    dueOn: dueOn,
    doneAt: doneAt,
  );

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    title,
    createdAt,
    isService,
    grounds,
    status,
    note,
    lines,
    approvedBy,
    dueOn,
    doneAt,
  ];
}

/// Closes [order]. The vehicle leaves the workshop unless another order still
/// grounds it, and a service restarts the interval.
(WorkOrder, Vehicle) finishOrder(
  WorkOrder order,
  Vehicle vehicle,
  List<WorkOrder> orders,
  DateTime now,
) {
  final blocked = orders.any(
    (o) =>
        o.id != order.id && o.vehicleId == vehicle.id && o.isOpen && o.grounds,
  );
  return (
    order.copyWith(status: OrderStatus.done, doneAt: now),
    vehicle.copyWith(
      inWorkshop: blocked,
      servicedKm: order.isService ? vehicle.odometer : null,
      servicedAt: order.isService ? now : null,
    ),
  );
}

enum CheckItem {
  brakes('Brakes and handbrake', critical: true),
  tyres('Tyres and wheel nuts', critical: true),
  lights('Lights and indicators', critical: true),
  steering('Steering', critical: true),
  mirrors('Mirrors and windscreen'),
  fluids('Oil, coolant and leaks'),
  loadArea('Doors and load straps'),
  safetyKit('Extinguisher and first aid');

  const CheckItem(this.label, {this.critical = false});

  final String label;

  /// A failure takes the vehicle off the road.
  final bool critical;
}

class Inspection extends Entity {
  const Inspection({
    required this.id,
    required this.vehicleId,
    required this.at,
    required this.by,
    this.failed = const {},
    this.note = '',
  });

  @override
  final String id;
  final String vehicleId;
  final DateTime at;
  final String by;
  final Set<CheckItem> failed;
  final String note;

  bool get grounds => failed.any((i) => i.critical);

  /// Repair order for the failed items, or null when everything passed.
  WorkOrder? toOrder(String number) => failed.isEmpty
      ? null
      : WorkOrder(
          id: number,
          vehicleId: vehicleId,
          title: 'Failed check: ${failed.map((i) => i.label).join(', ')}',
          createdAt: at,
          grounds: grounds,
          note: note,
        );

  @override
  List<Object?> get props => [id, vehicleId, at, by, failed, note];
}
