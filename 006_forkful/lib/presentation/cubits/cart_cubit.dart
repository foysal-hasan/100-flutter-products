import 'package:forkful/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/restaurant.dart';
import '../../domain/voucher.dart';

class CartCubit extends Cubit<Cart> {
  CartCubit() : super(const Cart());

  void add(Restaurant restaurant, CartLine line) =>
      emit(state.add(restaurant, line));

  void replace(String key, CartLine line) => emit(state.replace(key, line));

  void setQuantity(String key, int quantity) =>
      emit(state.setQuantity(key, quantity));

  void applyVoucher(Voucher? voucher) => emit(state.withVoucher(voucher));

  /// Replaces the whole cart, for reordering and undo.
  void restore(Cart cart) => emit(cart);

  void clear() => emit(const Cart());
}
