import 'package:stockroom/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../../domain/stock_count.dart';

/// Use cases that keep products, the movement ledger, orders and counts
/// consistent, and write the audit trail.
class StockDesk {
  StockDesk.of(BuildContext context)
    : _products = context.read<CollectionCubit<Product>>(),
      _movements = context.read<CollectionCubit<Movement>>(),
      _orders = context.read<CollectionCubit<PurchaseOrder>>(),
      _counts = context.read<CollectionCubit<StockCount>>(),
      _audit = context.read<CollectionCubit<AuditEntry>>(),
      actor = context.read<AccountCubit>().state.user?.name ?? 'You';

  final CollectionCubit<Product> _products;
  final CollectionCubit<Movement> _movements;
  final CollectionCubit<PurchaseOrder> _orders;
  final CollectionCubit<StockCount> _counts;
  final CollectionCubit<AuditEntry> _audit;
  final String actor;

  void log(String area, String summary) => _audit.add(
    AuditEntry(
      id: newId(),
      area: area,
      actor: actor,
      summary: summary,
      at: DateTime.now(),
    ),
  );

  /// Applies [movement] to the current stock. Returns false when it is no
  /// longer possible. [unitCost] updates the average cost of purchases.
  Future<bool> record(Movement movement, {double? unitCost}) async {
    final product = _products.byId(movement.productId);
    final moved = product == null ? null : movement.applyTo(product);
    if (moved == null) return false;
    final next = unitCost == null
        ? moved
        : moved.copyWith(
            cost: product!.averageCostAfter(movement.quantity, unitCost),
          );
    return await _products.update(next) && await _movements.add(movement);
  }

  Future<bool> reverse(Movement movement) async {
    final done = await record(
      movement.reversal(id: newId(), actor: actor, now: DateTime.now()),
    );
    if (done) {
      log(
        'Items',
        'Reversed ${movement.type.label.toLowerCase()} of ${movement.quantity.abs()} ${movement.productName}',
      );
    }
    return done;
  }

  Future<void> saveOrder(PurchaseOrder order, String supplier) async {
    final isNew = _orders.byId(order.id) == null;
    final saved = await (isNew ? _orders.add(order) : _orders.update(order));
    if (saved) {
      log(
        'Orders',
        '${isNew ? 'Drafted' : 'Edited'} ${order.number} for $supplier',
      );
    }
  }

  Future<void> placeOrder(PurchaseOrder order, String supplier) async {
    if (await _orders.update(order.copyWith(status: OrderStatus.ordered))) {
      log('Orders', 'Placed ${order.number} with $supplier');
    }
  }

  Future<void> cancelOrder(PurchaseOrder order) async {
    if (await _orders.update(order.copyWith(status: OrderStatus.cancelled))) {
      log('Orders', 'Cancelled ${order.number}');
    }
  }

  /// Books a delivery: stock, average cost, ledger and order status.
  Future<void> receive(PurchaseOrder order, Map<String, int> units) async {
    final next = order.receive(units);
    if (!await _orders.update(next)) return;
    for (final line in order.lines) {
      final count = units[line.productId] ?? 0;
      if (count == 0) continue;
      await record(
        Movement(
          id: newId(),
          productId: line.productId,
          productName: line.name,
          type: MovementType.stockIn,
          quantity: count,
          reason: 'Delivery',
          date: DateTime.now(),
          locationId: order.locationId,
          actor: actor,
          reference: order.number,
        ),
        unitCost: line.unitCost,
      );
    }
    final total = units.values.fold(0, (sum, n) => sum + n);
    log('Orders', 'Received $total units on ${order.number}');
  }

  Future<void> startCount(StockCount count, String location) async {
    if (await _counts.add(count)) {
      log('Counts', 'Started ${count.number} in $location');
    }
  }

  Future<void> submitCount(StockCount count) async {
    if (await _counts.update(count.withStatus(CountStatus.review))) {
      log('Counts', 'Submitted ${count.number} for review');
    }
  }

  Future<void> reopenCount(StockCount count) async {
    if (await _counts.update(count.withStatus(CountStatus.counting))) {
      log('Counts', 'Sent ${count.number} back for a recount');
    }
  }

  /// Posts corrections. Lines whose stock moved so far that the correction no
  /// longer fits are skipped and returned.
  Future<List<String>> postCount(StockCount count) async {
    if (!await _counts.update(count.withStatus(CountStatus.posted))) return [];
    final corrections = count.corrections(
      actor: actor,
      now: DateTime.now(),
      id: newId,
    );
    final skipped = <String>[];
    for (final movement in corrections) {
      if (!await record(movement)) skipped.add(movement.productName);
    }
    log(
      'Counts',
      corrections.isEmpty
          ? 'Posted ${count.number} without differences'
          : 'Posted ${count.number} with ${corrections.length - skipped.length} corrections',
    );
    return skipped;
  }
}
