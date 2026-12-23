import 'package:gadgetry/core/core.dart';

import 'gadget.dart';

/// Rounds an amount to whole cents.
double toCents(double amount) => (amount * 100).round() / 100;

/// Commercial rules of the store.
abstract final class StorePolicy {
  static const freeShippingFrom = 300.0;
  static const shippingFee = 12.0;
  static const promoCodes = {'BYTE5': 0.05};
  static const minForInstalments = 200.0;

  /// Three-year cover including accidents: 12 percent, at least 19.
  static double shieldFee(double price) {
    final fee = (price * 0.12).roundToDouble();
    return fee < 19 ? 19 : fee;
  }
}

class CartLine extends Entity {
  const CartLine({
    required this.id,
    required this.gadgetId,
    required this.name,
    required this.variant,
    required this.unitPrice,
    this.quantity = 1,
    this.hasShield = false,
  });

  static const maxQuantity = 5;

  @override
  final String id;
  final String gadgetId;
  final String name;

  /// Configuration, or empty when there is only one.
  final String variant;
  final double unitPrice;
  final int quantity;
  final bool hasShield;

  double get shieldTotal =>
      hasShield ? StorePolicy.shieldFee(unitPrice) * quantity : 0;

  double get total => unitPrice * quantity + shieldTotal;

  CartLine copyWith({int? quantity, bool? hasShield}) => CartLine(
    id: id,
    gadgetId: gadgetId,
    name: name,
    variant: variant,
    unitPrice: unitPrice,
    quantity: (quantity ?? this.quantity).clamp(1, maxQuantity),
    hasShield: hasShield ?? this.hasShield,
  );

  @override
  List<Object?> get props => [
    id,
    gadgetId,
    name,
    variant,
    unitPrice,
    quantity,
    hasShield,
  ];
}

/// Price breakdown in whole cents. The promo covers products, not cover plans.
/// Trade-in credit never exceeds the rest of the bill.
class CartSummary {
  const CartSummary._(
    this.products,
    this.shields,
    this.discount,
    this.shipping,
    this.credit,
  );

  factory CartSummary.of(
    List<CartLine> lines, {
    double discountRate = 0,
    double tradeIn = 0,
  }) {
    final products = toCents(
      lines.fold<double>(0, (sum, l) => sum + l.unitPrice * l.quantity),
    );
    final shields = toCents(
      lines.fold<double>(0, (sum, l) => sum + l.shieldTotal),
    );
    final discount = toCents(products * discountRate.clamp(0, 1));
    final shipping =
        lines.isEmpty || products - discount >= StorePolicy.freeShippingFrom
        ? 0.0
        : StorePolicy.shippingFee;
    final due = toCents(products + shields - discount + shipping);
    return CartSummary._(
      products,
      shields,
      discount,
      shipping,
      tradeIn > due ? due : tradeIn,
    );
  }

  final double products;
  final double shields;
  final double discount;
  final double shipping;

  /// Trade-in value used.
  final double credit;

  double get total =>
      toCents(products + shields - discount + shipping - credit);
}

/// Discount rate for [code], or null when the code is unknown.
double? promoRate(String code) =>
    StorePolicy.promoCodes[code.trim().toUpperCase()];

/// Why [line] cannot be bought right now, or null when it can. All
/// configurations of a gadget share its stock.
String? lineProblem(CartLine line, List<CartLine> lines, Gadget? gadget) {
  if (gadget == null) return 'No longer available';
  final wanted = lines
      .where((l) => l.gadgetId == line.gadgetId)
      .fold<int>(0, (sum, l) => sum + l.quantity);
  if (gadget.stock == 0) return 'Out of stock';
  return wanted > gadget.stock ? 'Only ${gadget.stock} left' : null;
}

/// One monthly payment.
class Instalment extends Equatable {
  const Instalment(this.dueOn, this.amount);

  final DateTime dueOn;
  final double amount;

  @override
  List<Object?> get props => [dueOn, amount];
}

/// Splits [total] into [months] interest-free payments. The first one takes
/// the odd cents, so the sum is exact. Dates stay within short months.
List<Instalment> instalments(double total, int months, DateTime from) {
  final cents = (total * 100).round();
  final each = cents ~/ months;
  return [
    for (var i = 0; i < months; i++)
      Instalment(
        addMonths(from, i),
        (each + (i == 0 ? cents - each * months : 0)) / 100,
      ),
  ];
}

/// The same day [months] later, or the last day of a shorter month.
DateTime addMonths(DateTime date, int months) {
  final lastDay = DateTime(date.year, date.month + months + 1, 0).day;
  return DateTime(
    date.year,
    date.month + months,
    date.day > lastDay ? lastDay : date.day,
  );
}
