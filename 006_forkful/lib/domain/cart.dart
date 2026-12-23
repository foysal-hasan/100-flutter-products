import 'package:forkful/core/core.dart' show Equatable;

import 'food_order.dart';
import 'restaurant.dart';
import 'voucher.dart';

class CartLine extends Equatable {
  const CartLine({
    required this.dish,
    this.options = const [],
    this.quantity = 1,
    this.note = '',
  });

  final Dish dish;
  final List<DishOption> options;
  final int quantity;
  final String note;

  /// Cents.
  int get unitPrice => dish.price + options.fold(0, (sum, o) => sum + o.price);
  int get total => unitPrice * quantity;

  /// Lines with the same dish, options and note merge.
  String get key => [
    dish.id,
    ...options.map((o) => o.id).toList()..sort(),
    note.trim(),
  ].join('|');

  /// The first required group that still needs a choice.
  OptionGroup? get missingGroup => dish.groups
      .where((g) => options.where(g.options.contains).length < g.min)
      .firstOrNull;

  /// Selects or deselects [option], replacing the previous choice in
  /// single-choice groups and ignoring picks above the group maximum.
  CartLine toggle(OptionGroup group, DishOption option) {
    if (options.contains(option)) {
      return group.isRequired && group.max == 1
          ? this
          : copyWith(options: options.where((o) => o != option).toList());
    }
    if (group.max == 1) {
      return copyWith(
        options: [...options.where((o) => !group.options.contains(o)), option],
      );
    }
    return options.where(group.options.contains).length >= group.max
        ? this
        : copyWith(options: [...options, option]);
  }

  CartLine copyWith({List<DishOption>? options, int? quantity, String? note}) =>
      CartLine(
        dish: dish,
        options: options ?? this.options,
        quantity: quantity ?? this.quantity,
        note: note ?? this.note,
      );

  @override
  List<Object?> get props => [dish, options, quantity, note];
}

/// A basket from a single restaurant.
class Cart extends Equatable {
  const Cart({this.restaurant, this.lines = const [], this.voucher});

  static const maxPerLine = 20;

  final Restaurant? restaurant;
  final List<CartLine> lines;
  final Voucher? voucher;

  bool get isEmpty => lines.isEmpty;
  int get count => lines.fold(0, (sum, l) => sum + l.quantity);
  int get subtotal => lines.fold(0, (sum, l) => sum + l.total);

  /// Cents still needed to reach the restaurant minimum.
  int get shortfall =>
      ((restaurant?.minOrder ?? 0) - subtotal).clamp(0, 1 << 31);

  Cart add(Restaurant from, CartLine line) {
    if (restaurant?.id != from.id) return Cart(restaurant: from, lines: [line]);
    final merged = lines.any((l) => l.key == line.key);
    return Cart(
      restaurant: from,
      voucher: voucher,
      lines: [
        for (final l in lines)
          l.key == line.key
              ? l.copyWith(
                  quantity: (l.quantity + line.quantity).clamp(1, maxPerLine),
                )
              : l,
        if (!merged) line,
      ],
    );
  }

  /// Swaps the line identified by [key] for an edited one.
  Cart replace(String key, CartLine line) {
    final index = lines.indexWhere((l) => l.key == key);
    if (index < 0) return this;
    final rest = Cart(
      restaurant: restaurant,
      voucher: voucher,
      lines: [...lines]..removeAt(index),
    );
    return rest.lines.any((l) => l.key == line.key)
        ? rest.add(restaurant!, line)
        : Cart(
            restaurant: restaurant,
            voucher: voucher,
            lines: [...rest.lines]..insert(index, line),
          );
  }

  Cart setQuantity(String key, int quantity) {
    final next = [
      for (final l in lines)
        if (l.key != key)
          l
        else if (quantity > 0)
          l.copyWith(quantity: quantity.clamp(1, maxPerLine)),
    ];
    return next.isEmpty
        ? const Cart()
        : Cart(restaurant: restaurant, lines: next, voucher: voucher);
  }

  Cart withVoucher(Voucher? value) =>
      Cart(restaurant: restaurant, lines: lines, voucher: value);

  /// Rebuilds a cart from a past order at today's prices. Returns the names of
  /// dishes that are gone or sold out.
  static (Cart, List<String>) reorder(Restaurant restaurant, FoodOrder order) {
    var cart = const Cart();
    final missing = <String>[];
    for (final item in order.items) {
      final dish = restaurant.dish(item.dishId);
      if (dish == null || dish.soldOut) {
        missing.add(item.name);
        continue;
      }
      final all = dish.groups.expand((g) => g.options);
      final line = CartLine(
        dish: dish,
        quantity: item.quantity,
        note: item.note,
        options: all.where((o) => item.optionIds.contains(o.id)).toList(),
      );
      line.missingGroup == null
          ? cart = cart.add(restaurant, line)
          : missing.add(item.name);
    }
    return (cart, missing);
  }

  @override
  List<Object?> get props => [restaurant, lines, voucher];
}
