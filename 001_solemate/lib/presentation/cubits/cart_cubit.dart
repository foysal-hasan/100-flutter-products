import 'package:solemate/core/core.dart';

import '../../domain/cart_line.dart';

class CartCubit extends CollectionCubit<CartLine> {
  CartCubit(super.repository);

  int get count => items.fold(0, (sum, line) => sum + line.quantity);

  /// Adds [line], merging quantities of the same size up to [limit] pairs.
  /// Returns false when the cart already holds as many as allowed.
  Future<bool> addLine(CartLine line, {required int limit}) async {
    final existing = byId(line.id);
    if (existing == null) return limit > 0 && await add(line);
    final next = existing.copyWith(quantity: existing.quantity + line.quantity);
    if (next.quantity > limit || next.quantity == existing.quantity) {
      return false;
    }
    return update(next);
  }

  Future<void> clear() async {
    for (final line in [...items]) {
      await remove(line.id);
    }
  }
}
