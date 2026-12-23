import 'package:gadgetry/core/core.dart';

import '../../domain/cart.dart';

class CartCubit extends CollectionCubit<CartLine> {
  CartCubit(super.repository);

  int get count => items.fold(0, (sum, line) => sum + line.quantity);

  /// Adds [line], merging quantities of the same configuration. Returns false
  /// when the cart already holds the whole [stock].
  Future<bool> addLine(CartLine line, {required int stock}) async {
    final wanted = items
        .where((l) => l.gadgetId == line.gadgetId)
        .fold<int>(line.quantity, (sum, l) => sum + l.quantity);
    if (wanted > stock) return false;
    final existing = byId(line.id);
    if (existing == null) return add(line);
    final next = existing.copyWith(
      quantity: existing.quantity + line.quantity,
      hasShield: existing.hasShield || line.hasShield,
    );
    return next.quantity != existing.quantity && await update(next);
  }

  Future<void> clear() async {
    for (final line in [...items]) {
      await remove(line.id);
    }
  }
}
