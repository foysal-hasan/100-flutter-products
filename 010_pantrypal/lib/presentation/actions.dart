import 'package:pantrypal/core/core.dart';

import '../domain/clock.dart';
import '../domain/pantry_event.dart';
import '../domain/pantry_item.dart';
import '../domain/shopping.dart';
import 'formatting.dart';

/// Stock changes. Each one updates the item, writes to the history and can be
/// undone.
extension PantryActions on BuildContext {
  String get _me =>
      read<AccountCubit>().state.user?.name.split(' ').first ?? 'Me';

  void undoBar(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  /// Removes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String label) {
    final collection = read<CollectionCubit<T>>()..remove(item.id);
    undoBar('$label removed', () => collection.add(item));
  }

  PantryEvent eventFor(
    PantryItem item,
    EventKind kind,
    int quantity, {
    String reason = '',
    int? value,
  }) => PantryEvent(
    id: newId(),
    kind: kind,
    itemId: item.id,
    itemName: item.name,
    group: item.group,
    quantity: quantity,
    unit: item.unit,
    value: value ?? quantity * item.price,
    at: Clock.now(),
    by: _me,
    reason: reason,
  );

  Future<void> _change(
    PantryItem before,
    PantryItem after,
    PantryEvent event,
    String message,
  ) async {
    final items = read<CollectionCubit<PantryItem>>();
    final events = read<CollectionCubit<PantryEvent>>();
    undoBar(message, () async {
      await items.update(before);
      await events.remove(event.id);
    });
    if (await items.update(after)) await events.add(event);
  }

  /// Uses [amount] units, from [batchId] or oldest first.
  Future<void> useItem(PantryItem item, int amount, {String? batchId}) =>
      _change(
        item,
        batchId == null ? item.use(amount) : item.takeFrom(batchId, amount),
        eventFor(item, EventKind.used, amount),
        '${item.name}, ${amountLabel(amount, item.unit)} used',
      );

  Future<void> wasteItem(
    PantryItem item,
    String batchId,
    int amount,
    String reason,
  ) => _change(
    item,
    item.takeFrom(batchId, amount),
    eventFor(item, EventKind.wasted, amount, reason: reason),
    '${item.name}, ${amountLabel(amount, item.unit)} thrown away',
  );

  Future<void> openBatch(PantryItem item, String batchId) => _change(
    item,
    item.open(batchId, Clock.now(), newId),
    eventFor(item, EventKind.opened, 1, value: 0),
    '${item.name} opened, good for ${countLabel(item.openDays ?? 0, 'day')}',
  );

  Future<void> addToShopping(PantryItem item) async {
    final cubit = read<CollectionCubit<ShoppingEntry>>();
    final existing = cubit.items.where((e) => e.itemId == item.id).firstOrNull;
    if (existing != null && !existing.skipped) {
      toast('${item.name} is already on the list');
      return;
    }
    toast('${item.name} is on the shopping list');
    existing == null
        ? await cubit.add(suggestionFor(item, id: newId()))
        : await cubit.update(existing.copyWith(skipped: false));
  }
}
