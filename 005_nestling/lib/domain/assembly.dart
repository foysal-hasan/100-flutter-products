import 'package:nestling/core/core.dart';

import 'delivery.dart';
import 'order.dart';

/// Finished steps of one delivered item. The id is an [OwnedItem] id.
class AssemblyProgress extends Entity {
  const AssemblyProgress({required this.id, required this.doneSteps});

  @override
  final String id;
  final Set<int> doneSteps;

  AssemblyProgress toggle(int step) => AssemblyProgress(
    id: id,
    doneSteps: doneSteps.contains(step)
        ? doneSteps.where((s) => s != step).toSet()
        : {...doneSteps, step},
  );

  @override
  List<Object?> get props => [id, doneSteps];
}

/// A free replacement for a missing or broken part.
class PartRequest extends Entity {
  const PartRequest({
    required this.id,
    required this.itemId,
    required this.code,
    required this.name,
    required this.quantity,
    required this.requestedAt,
  });

  static const travel = Duration(days: 3);

  @override
  final String id;
  final String itemId;
  final String code;
  final String name;
  final int quantity;
  final DateTime requestedAt;

  DateTime get arrivesAt => requestedAt.add(travel);

  bool hasArrived(DateTime now) => !now.isBefore(arrivesAt);

  @override
  List<Object?> get props => [id, itemId, code, name, quantity, requestedAt];
}

/// A delivered piece the customer lives with.
class OwnedItem extends Equatable {
  const OwnedItem({
    required this.id,
    required this.furnitureId,
    required this.name,
    required this.finish,
    required this.since,
    required this.orderId,
    required this.isBuiltByUs,
  });

  /// Order id and line id.
  final String id;
  final String furnitureId;
  final String name;
  final String finish;
  final DateTime since;
  final String orderId;
  final bool isBuiltByUs;

  @override
  List<Object?> get props => [
    id,
    furnitureId,
    name,
    finish,
    since,
    orderId,
    isBuiltByUs,
  ];
}

/// Everything delivered and kept, newest first.
List<OwnedItem> ownedItems(List<Order> orders, DateTime now) => [
  for (final order in orders)
    if (order.isDeliveredAt(now))
      for (final line in order.lines)
        if (!order.returnedLineIds.contains(line.id))
          OwnedItem(
            id: '${order.id}_${line.id}',
            furnitureId: line.furnitureId,
            name: line.name,
            finish: line.finish,
            since: order.deliveryDay,
            orderId: order.id,
            isBuiltByUs: order.level == ServiceLevel.assembly,
          ),
]..sort((a, b) => b.since.compareTo(a.since));
