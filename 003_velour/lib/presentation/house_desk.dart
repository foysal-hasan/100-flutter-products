import 'package:velour/core/core.dart';

import '../domain/address.dart';
import '../domain/bag.dart';
import '../domain/garment.dart';
import '../domain/look.dart';
import '../domain/order.dart';
import '../domain/wardrobe.dart';
import 'cubits/bag_cubit.dart';

/// The client's wardrobe; rebuilds with orders and wears.
List<WardrobeItem> watchWardrobe(BuildContext context) => wardrobeOf(
  context.watch<CollectionCubit<Order>>().items,
  context.watch<CollectionCubit<Wear>>().items,
  DateTime.now(),
);

void showUndo(BuildContext context, String message, VoidCallback undo) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );

/// Use cases that touch several collections.
class HouseDesk {
  HouseDesk.of(BuildContext context)
    : _garments = context.read<CollectionCubit<Garment>>(),
      _orders = context.read<CollectionCubit<Order>>(),
      _wears = context.read<CollectionCubit<Wear>>(),
      _plans = context.read<CollectionCubit<PlannedLook>>(),
      _bag = context.read<BagCubit>();

  final CollectionCubit<Garment> _garments;
  final CollectionCubit<Order> _orders;
  final CollectionCubit<Wear> _wears;
  final CollectionCubit<PlannedLook> _plans;
  final BagCubit _bag;

  /// Stores the order, or returns null when it could not be placed.
  Future<Order?> place({
    required OrderKind kind,
    required Address address,
    required double discountRate,
  }) async {
    final now = DateTime.now();
    final lines = _bag.items;
    final isBlocked =
        lines.isEmpty ||
        lines.any(
          (l) => lineProblem(l, lines, _garments.byId(l.garmentId)) != null,
        ) ||
        kind == OrderKind.trial &&
            trialProblem(lines, _orders.items, now) != null;
    if (isBlocked) return null;
    final isTrial = kind == OrderKind.trial;
    final summary = BagSummary.of(lines, discountRate: discountRate);
    final order = Order(
      id: 'VL-${now.millisecondsSinceEpoch % 100000}',
      kind: kind,
      placedAt: now,
      lines: lines,
      discount: isTrial ? 0 : summary.discount,
      shipping: isTrial ? 0 : summary.shipping,
      recipient: address.recipient,
      address: address.oneLine,
    );
    if (!await _orders.add(order)) return null;
    await _moveStock(lines, -1);
    await _bag.clear();
    return order;
  }

  Future<bool> cancel(Order order) async {
    final now = DateTime.now();
    if (!order.canCancel(now)) return false;
    if (!await _orders.update(order.copyWith(cancelledAt: now))) return false;
    await _moveStock(order.lines, 1);
    return true;
  }

  /// Sends [lineIds] back. For a trial this also settles the box.
  Future<bool> sendBack(Order order, Set<String> lineIds) async {
    final isDone = await _orders.update(
      order.copyWith(
        returnedLineIds: lineIds.toList(),
        returnedAt: DateTime.now(),
      ),
    );
    if (isDone) {
      await _moveStock(
        order.lines.where((l) => lineIds.contains(l.id)).toList(),
        1,
      );
    }
    return isDone;
  }

  /// Marks the plan worn and logs a wear for every owned piece of [look].
  /// Returns the logged wears so they can be undone.
  Future<List<Wear>> wear(
    PlannedLook plan,
    Look look,
    List<WardrobeItem> wardrobe,
  ) async {
    final owned = {for (final item in wardrobe) item.id};
    final logged = <Wear>[];
    for (final piece in look.pieces.values) {
      final itemId = WardrobeItem.idFor(piece.garmentId, piece.colour);
      if (!owned.contains(itemId)) continue;
      final wear = Wear(id: newId(), itemId: itemId, day: plan.day);
      if (await _wears.add(wear)) logged.add(wear);
    }
    await _plans.update(
      PlannedLook(id: plan.id, lookId: plan.lookId, isWorn: true),
    );
    return logged;
  }

  Future<void> undoWear(PlannedLook plan, List<Wear> wears) async {
    for (final wear in wears) {
      await _wears.remove(wear.id);
    }
    await _plans.update(plan);
  }

  Future<void> _moveStock(List<BagLine> lines, int direction) async {
    for (final line in lines) {
      final piece = _garments.byId(line.garmentId);
      if (piece != null) {
        await _garments.update(piece.withStockChange(line.size, direction));
      }
    }
  }
}
