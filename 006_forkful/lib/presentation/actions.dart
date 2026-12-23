import 'package:forkful/core/core.dart';

import '../domain/address.dart';
import '../domain/cart.dart';
import '../domain/food_order.dart';
import '../domain/payment_card.dart';
import '../domain/restaurant.dart';
import '../domain/voucher.dart';
import 'cubits/cart_cubit.dart';
import 'pages/cart_page.dart';

/// User actions shared by several screens.
extension ForkfulActions on BuildContext {
  /// Removes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String label) {
    final collection = read<CollectionCubit<T>>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => collection.add(item),
          ),
        ),
      );
  }

  void toggleFavourite(Restaurant r) => read<CollectionCubit<Restaurant>>()
      .update(r.copyWith(favourite: !r.favourite));

  Future<void> makeDefaultAddress(Address address) async {
    final cubit = read<CollectionCubit<Address>>();
    for (final a in cubit.items.where((a) => a.isDefault)) {
      await cubit.update(a.copyWith(isDefault: false));
    }
    await cubit.update(address.copyWith(isDefault: true));
  }

  Future<void> makeDefaultCard(PaymentCard card) async {
    final cubit = read<CollectionCubit<PaymentCard>>();
    for (final c in cubit.items.where((c) => c.isDefault)) {
      await cubit.update(c.copyWith(isDefault: false));
    }
    await cubit.update(card.copyWith(isDefault: true));
  }

  /// Adds a line, asking first when it would replace another restaurant's cart.
  Future<bool> addToCart(Restaurant restaurant, CartLine line) async {
    final cart = read<CartCubit>();
    final current = cart.state.restaurant;
    if (current != null && current.id != restaurant.id) {
      final replace = await confirm(
        title: 'Start a new cart?',
        message: 'Your cart has dishes from ${current.name}.',
        action: 'Replace',
      );
      if (!replace) return false;
    }
    cart.add(restaurant, line);
    return true;
  }

  /// Fills the cart from [order] and opens it, reporting anything unavailable.
  void orderAgain(FoodOrder order) {
    final restaurant = read<CollectionCubit<Restaurant>>().byId(
      order.restaurantId,
    );
    if (restaurant == null) {
      toast('${order.restaurantName} is no longer available');
      return;
    }
    final (cart, missing) = Cart.reorder(restaurant, order);
    if (cart.isEmpty) {
      toast('Nothing from this order is available today');
      return;
    }
    final cubit = read<CartCubit>();
    final previous = cubit.state;
    cubit.restore(cart);
    push<void>(const CartPage());
    if (missing.isNotEmpty) {
      toast('Not available: ${missing.join(', ')}');
    } else if (!previous.isEmpty) {
      ScaffoldMessenger.of(this).showSnackBar(
        SnackBar(
          content: const Text('Your previous cart was replaced'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.restore(previous),
          ),
        ),
      );
    }
  }

  /// Cancels [order] and returns its voucher.
  Future<bool> cancelOrder(FoodOrder order, DateTime at) async {
    final orders = read<CollectionCubit<FoodOrder>>();
    final vouchers = read<CollectionCubit<Voucher>>();
    final saved = await orders.update(order.copyWith(cancelledAt: at));
    final voucher = order.voucherId == null
        ? null
        : vouchers.byId(order.voucherId!);
    if (saved && voucher != null) await vouchers.update(voucher.markUsed(null));
    return saved;
  }
}
