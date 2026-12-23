import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';

class CartCubit extends CollectionCubit<CartLine> {
  CartCubit(super.repository);

  int get count => items.fold(0, (sum, line) => sum + line.quantity);

  /// Adds [line], merging quantities of the same variant. Returns false when
  /// the basket already holds the whole [stock].
  Future<bool> addLine(CartLine line, {required int stock}) async {
    if (inCart(items, line.productId) + line.quantity > stock) return false;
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
