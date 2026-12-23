import 'package:nestling/core/core.dart';

import '../../domain/cart.dart';

class CartCubit extends CollectionCubit<CartLine> {
  CartCubit(super.repository);

  int get count => items.fold(0, (sum, line) => sum + line.quantity);

  /// Adds [line], merging quantities of the same finish. Returns false at the
  /// quantity limit.
  Future<bool> addLine(CartLine line) async {
    final existing = byId(line.id);
    if (existing == null) return add(line);
    final next = existing.copyWith(quantity: existing.quantity + line.quantity);
    return next.quantity != existing.quantity && await update(next);
  }

  Future<void> clear() async {
    for (final line in [...items]) {
      await remove(line.id);
    }
  }
}
