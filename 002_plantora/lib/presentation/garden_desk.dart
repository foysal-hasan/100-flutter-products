import 'package:plantora/core/core.dart';

import '../domain/address.dart';
import '../domain/care_schedule.dart';
import '../domain/cart.dart';
import '../domain/garden.dart';
import '../domain/order.dart';
import '../domain/plant.dart';
import '../domain/product.dart';
import '../domain/space.dart';
import 'cubits/cart_cubit.dart';
import 'cubits/preferences_cubit.dart';

/// The care schedule for the current data; rebuilds when any of it changes.
CareSchedule watchSchedule(BuildContext context) => CareSchedule(
  species: context.watch<CollectionCubit<Plant>>().items,
  spaces: context.watch<CollectionCubit<Space>>().items,
  events: context.watch<CollectionCubit<CareEvent>>().items,
  isSouthern: context.watch<PreferencesCubit>().state.isSouthern,
  now: DateTime.now(),
);

/// The plant or supply behind a cart line, or null when it was withdrawn.
Product? watchProduct(BuildContext context, String id) =>
    context.watch<CollectionCubit<Plant>>().byId(id) ??
    context.watch<CollectionCubit<Supply>>().byId(id);

/// Use cases that touch several collections.
class GardenDesk {
  GardenDesk.of(BuildContext context)
    : _messenger = ScaffoldMessenger.of(context),
      _plants = context.read<CollectionCubit<Plant>>(),
      _supplies = context.read<CollectionCubit<Supply>>(),
      _garden = context.read<CollectionCubit<GardenPlant>>(),
      _events = context.read<CollectionCubit<CareEvent>>(),
      _journal = context.read<CollectionCubit<JournalEntry>>(),
      _orders = context.read<CollectionCubit<Order>>(),
      _cart = context.read<CartCubit>();

  final ScaffoldMessengerState _messenger;
  final CollectionCubit<Plant> _plants;
  final CollectionCubit<Supply> _supplies;
  final CollectionCubit<GardenPlant> _garden;
  final CollectionCubit<CareEvent> _events;
  final CollectionCubit<JournalEntry> _journal;
  final CollectionCubit<Order> _orders;
  final CartCubit _cart;

  void _undoable(String message, VoidCallback undo) => _messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  /// Logs [kind] for [plants] now and offers to undo it.
  Future<void> log(List<GardenPlant> plants, CareKind kind) async {
    final now = DateTime.now();
    final added = <CareEvent>[];
    for (final plant in plants) {
      final event = CareEvent(
        id: newId(),
        plantId: plant.id,
        kind: kind,
        at: now,
      );
      if (await _events.add(event)) added.add(event);
    }
    if (added.isEmpty) return;
    _undoable(
      plants.length == 1
          ? '${kind.done} ${plants.first.nickname}'
          : '${kind.done} ${added.length} plants',
      () async {
        for (final event in added) {
          await _events.remove(event.id);
        }
      },
    );
  }

  Future<void> snooze(CareTask task) async {
    final now = DateTime.now();
    final isSaved = await _garden.update(
      task.plant.snooze(task.kind, DateTime(now.year, now.month, now.day + 2)),
    );
    if (isSaved) {
      _undoable(
        '${task.plant.nickname} can wait two days',
        () => _garden.update(task.plant),
      );
    }
  }

  Future<void> removeEvent(CareEvent event) async {
    if (await _events.remove(event.id)) {
      _undoable('Entry removed', () => _events.add(event));
    }
  }

  Future<void> removeEntry(JournalEntry entry) async {
    if (await _journal.remove(entry.id)) {
      _undoable('Note deleted', () => _journal.add(entry));
    }
  }

  /// Removes a plant. Its log stays, so undo restores the full history.
  Future<void> removePlant(GardenPlant plant) async {
    if (await _garden.remove(plant.id)) {
      _undoable('${plant.nickname} left the garden', () => _garden.add(plant));
    }
  }

  /// Stores the order, or returns null when it could not be placed.
  Future<Order?> place({
    required Address address,
    required DateTime deliveryDay,
    required double discountRate,
  }) async {
    final now = DateTime.now();
    final lines = _cart.items;
    if (lines.isEmpty ||
        lines.any(
          (l) => lineProblem(l, lines, _product(l.productId)) != null,
        )) {
      return null;
    }
    final summary = CartSummary.of(lines, discountRate: discountRate);
    final order = Order(
      id: 'PL-${now.millisecondsSinceEpoch % 100000}',
      placedAt: now,
      deliveryDay: deliveryDay,
      lines: lines,
      subtotal: summary.subtotal,
      discount: summary.discount,
      shipping: summary.shipping,
      recipient: address.recipient,
      address: address.oneLine,
    );
    if (!await _orders.add(order)) return null;
    await _moveStock(lines, -1);
    await _cart.clear();
    return order;
  }

  Future<bool> cancel(Order order) async {
    final now = DateTime.now();
    if (!order.canCancel(now)) return false;
    if (!await _orders.update(order.copyWith(cancelledAt: now))) return false;
    await _moveStock(order.lines, 1);
    return true;
  }

  /// Marks [line] as planted once the plant is in the garden.
  Future<void> markPlanted(Order order, CartLine line) => _orders.update(
    order.copyWith(plantedLineIds: [...order.plantedLineIds, line.id]),
  );

  Product? _product(String id) => _plants.byId(id) ?? _supplies.byId(id);

  Future<void> _moveStock(List<CartLine> lines, int direction) async {
    for (final line in lines) {
      final change = direction * line.quantity;
      if (_plants.byId(line.productId) case final plant?) {
        await _plants.update(plant.withStock(plant.stock + change));
      } else if (_supplies.byId(line.productId) case final supply?) {
        await _supplies.update(supply.withStock(supply.stock + change));
      }
    }
  }
}
