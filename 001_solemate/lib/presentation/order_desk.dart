import 'package:solemate/core/core.dart';

import '../domain/address.dart';
import '../domain/cart_line.dart';
import '../domain/cart_summary.dart';
import '../domain/drop.dart';
import '../domain/order.dart';
import '../domain/sneaker.dart';
import '../domain/store_policy.dart';
import 'cubits/cart_cubit.dart';

/// Keeps orders, stock, the cart and draw entries consistent.
class OrderDesk {
  OrderDesk.of(BuildContext context)
    : _sneakers = context.read<CollectionCubit<Sneaker>>(),
      _entries = context.read<CollectionCubit<DropEntry>>(),
      _orders = context.read<CollectionCubit<Order>>(),
      _cart = context.read<CartCubit>();

  final CollectionCubit<Sneaker> _sneakers;
  final CollectionCubit<DropEntry> _entries;
  final CollectionCubit<Order> _orders;
  final CartCubit _cart;

  /// Stores the order, or returns null when it could not be placed.
  Future<Order?> place({
    required Address address,
    required DeliveryMethod method,
    required double discountRate,
  }) async {
    final now = DateTime.now();
    final lines = _cart.items;
    if (lines.isEmpty ||
        lines.any(
          (line) =>
              lineProblem(line, _sneakers.byId(line.productId), now) != null,
        )) {
      return null;
    }
    final summary = CartSummary.of(
      lines,
      discountRate: discountRate,
      method: method,
    );
    final order = Order(
      id: 'SM-${now.millisecondsSinceEpoch % 100000}',
      placedAt: now,
      lines: lines,
      subtotal: summary.subtotal,
      discount: summary.discount,
      shipping: summary.shipping,
      recipient: address.recipient,
      address: address.oneLine,
      method: method,
    );
    if (!await _orders.add(order)) return null;
    await _moveStock(lines, -1);
    for (final line in lines) {
      final entry = line.dropId == null ? null : _entries.byId(line.dropId!);
      if (entry != null) {
        await _entries.update(entry.copyWith(isPurchased: true));
      }
    }
    await _cart.clear();
    return order;
  }

  /// Cancels [order] and puts its pairs back on sale.
  Future<bool> cancel(Order order) async {
    final now = DateTime.now();
    if (!order.canCancel(now)) return false;
    if (!await _orders.update(order.cancelled(now))) return false;
    await _moveStock(order.lines, 1);
    return true;
  }

  /// Puts every pair of [order] that is still in stock back in the cart and
  /// returns how many lines were added.
  Future<int> reorder(Order order) async {
    final now = DateTime.now();
    var added = 0;
    for (final line in order.lines) {
      final shoe = _sneakers.byId(line.productId);
      if (shoe == null || shoe.isDropOnly) continue;
      final isAdded = await _cart.addLine(
        CartLine(
          id: line.id,
          productId: shoe.id,
          name: shoe.name,
          size: line.size,
          unitPrice: shoe.price,
        ),
        limit: shoe.availableAt(line.size, now),
      );
      if (isAdded) added++;
    }
    return added;
  }

  Future<void> _moveStock(List<CartLine> lines, int direction) async {
    for (final line in lines) {
      final shoe = _sneakers.byId(line.productId);
      if (shoe == null) continue;
      await _sneakers.update(
        shoe.withStockChange(line.size, direction * line.quantity),
      );
    }
  }
}
