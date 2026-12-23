import 'package:gadgetry/core/core.dart';

import '../domain/address.dart';
import '../domain/cart.dart';
import '../domain/device.dart';
import '../domain/gadget.dart';
import '../domain/order.dart';
import '../domain/trade_in.dart';
import 'cubits/cart_cubit.dart';

/// The customer's devices; rebuilds with orders and registrations.
List<Device> watchDevices(BuildContext context) => devicesOf(
  context.watch<CollectionCubit<Order>>().items,
  context.watch<CollectionCubit<Device>>().items,
  context.watch<CollectionCubit<Gadget>>().items,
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
class ServiceDesk {
  ServiceDesk.of(BuildContext context)
    : _gadgets = context.read<CollectionCubit<Gadget>>(),
      _orders = context.read<CollectionCubit<Order>>(),
      _tradeIns = context.read<CollectionCubit<TradeIn>>(),
      _cart = context.read<CartCubit>();

  final CollectionCubit<Gadget> _gadgets;
  final CollectionCubit<Order> _orders;
  final CollectionCubit<TradeIn> _tradeIns;
  final CartCubit _cart;

  /// Stores the order, or returns null when it could not be placed.
  Future<Order?> place({
    required Address address,
    required double discountRate,
    required int months,
    TradeIn? tradeIn,
  }) async {
    final now = DateTime.now();
    final lines = _cart.items;
    final isBlocked =
        lines.isEmpty ||
        lines.any(
          (l) => lineProblem(l, lines, _gadgets.byId(l.gadgetId)) != null,
        ) ||
        tradeIn != null && tradeIn.statusAt(now) != TradeInStatus.ready;
    if (isBlocked) return null;
    final summary = CartSummary.of(
      lines,
      discountRate: discountRate,
      tradeIn: tradeIn?.value ?? 0,
    );
    final order = Order(
      id: 'GX-${now.millisecondsSinceEpoch % 100000}',
      placedAt: now,
      lines: lines,
      discount: summary.discount,
      shipping: summary.shipping,
      credit: summary.credit,
      recipient: address.recipient,
      address: address.oneLine,
      months: months,
      tradeInId: tradeIn?.id,
    );
    if (!await _orders.add(order)) return null;
    await _moveStock(lines, -1);
    if (tradeIn != null) await _tradeIns.update(tradeIn.usedOn(order.id));
    await _cart.clear();
    return order;
  }

  /// Cancels [order], restocks it and frees its trade-in offer.
  Future<bool> cancel(Order order) async {
    final now = DateTime.now();
    if (!order.canCancel(now)) return false;
    if (!await _orders.update(order.copyWith(cancelledAt: now))) return false;
    await _moveStock(order.lines, 1);
    final offer = _tradeIns.byId(order.tradeInId ?? '');
    if (offer != null) await _tradeIns.update(offer.usedOn(null));
    return true;
  }

  Future<bool> returnLine(Order order, CartLine line) async {
    if (!order.canReturn(line, DateTime.now())) return false;
    final isDone = await _orders.update(
      order.copyWith(returnedLineIds: [...order.returnedLineIds, line.id]),
    );
    if (isDone) await _moveStock([line], 1);
    return isDone;
  }

  /// Claims every open price difference of [order] and returns the refund.
  Future<double> matchPrices(Order order) async {
    final now = DateTime.now();
    final matches = {
      for (final line in order.lines)
        line.id: ?order.priceMatchFor(line, _gadgets.byId(line.gadgetId), now),
    };
    if (matches.isEmpty) return 0;
    final isDone = await _orders.update(
      order.copyWith(priceMatches: {...order.priceMatches, ...matches}),
    );
    return isDone ? toCents(matches.values.fold(0, (a, b) => a + b)) : 0;
  }

  Future<void> _moveStock(List<CartLine> lines, int direction) async {
    for (final line in lines) {
      final gadget = _gadgets.byId(line.gadgetId);
      if (gadget != null) {
        await _gadgets.update(
          gadget.withStock(gadget.stock + direction * line.quantity),
        );
      }
    }
  }
}
