import 'package:nestling/core/core.dart';

import '../domain/address.dart';
import '../domain/cart.dart';
import '../domain/delivery.dart';
import '../domain/floor_plan.dart';
import '../domain/furniture.dart';
import '../domain/home_access.dart';
import '../domain/order.dart';
import 'cubits/cart_cubit.dart';

/// Catalogue by id; rebuilds when it changes.
Map<String, Furniture> watchCatalog(BuildContext context) => {
  for (final piece in context.watch<CollectionCubit<Furniture>>().items)
    piece.id: piece,
};

void showUndo(BuildContext context, String message, VoidCallback undo) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );

CartLine lineFor(Furniture piece, String finish, {int quantity = 1}) =>
    CartLine(
      id: CartLine.idFor(piece.id, finish),
      furnitureId: piece.id,
      name: piece.name,
      finish: finish,
      unitPrice: piece.price,
      weightKg: piece.weightKg,
      assemblyMinutes: piece.assemblyMinutes,
      leadDays: piece.leadDays,
      quantity: quantity,
    );

/// Use cases that touch several collections.
class HomeDesk {
  HomeDesk.of(BuildContext context)
    : _catalog = context.read<CollectionCubit<Furniture>>(),
      _calendar = context.read<CollectionCubit<DeliveryDay>>(),
      _access = context.read<CollectionCubit<HomeAccess>>(),
      _orders = context.read<CollectionCubit<Order>>(),
      _cart = context.read<CartCubit>();

  final CollectionCubit<Furniture> _catalog;
  final CollectionCubit<DeliveryDay> _calendar;
  final CollectionCubit<HomeAccess> _access;
  final CollectionCubit<Order> _orders;
  final CartCubit _cart;

  /// Puts every piece of [plan] in the cart and returns how many were added.
  Future<int> buyPlan(RoomPlan plan) async {
    var added = 0;
    for (final placement in plan.placements) {
      final piece = _catalog.byId(placement.furnitureId);
      if (piece == null) continue;
      if (await _cart.addLine(lineFor(piece, placement.finish))) added++;
    }
    return added;
  }

  /// Stores the order, or returns null when the window is no longer free or
  /// the order could not be saved.
  Future<Order?> place({
    required Address address,
    required ServiceLevel level,
    required DateTime day,
    required DeliveryWindow window,
    required double discountRate,
  }) async {
    final now = DateTime.now();
    final lines = _cart.items;
    final isFree = freeWindows(
      day,
      _calendar.items,
      assemblyMinutes: level == ServiceLevel.assembly
          ? totalAssembly(lines)
          : 0,
    ).contains(window);
    if (lines.isEmpty || !isFree) return null;
    final quote = Quote.of(
      lines,
      discountRate: discountRate,
      level: level,
      access: _access.items.firstOrNull,
    );
    final order = Order(
      id: 'NS-${now.millisecondsSinceEpoch % 100000}',
      placedAt: now,
      lines: lines,
      discount: quote.discount,
      shipping: quote.shipping,
      service: toCents(quote.service + quote.carrying),
      level: level,
      deliveryDay: day,
      window: window,
      recipient: address.recipient,
      address: address.oneLine,
    );
    if (!await _orders.add(order)) return null;
    await _cart.clear();
    return order;
  }

  Future<bool> cancel(Order order) async {
    final now = DateTime.now();
    return order.canChange(now) &&
        await _orders.update(order.copyWith(cancelledAt: now));
  }

  Future<bool> returnLine(Order order, CartLine line) async =>
      order.canReturn(line, DateTime.now()) &&
      await _orders.update(
        order.copyWith(returnedLineIds: [...order.returnedLineIds, line.id]),
      );
}
