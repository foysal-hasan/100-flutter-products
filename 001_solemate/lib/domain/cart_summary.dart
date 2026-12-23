import 'cart_line.dart';
import 'sneaker.dart';
import 'store_policy.dart';

/// Price breakdown for a cart in whole cents. Promo codes do not apply to
/// drops; delivery is free from [StorePolicy.freeShippingFrom] with the
/// standard method.
class CartSummary {
  const CartSummary._(this.subtotal, this.discount, this.shipping);

  factory CartSummary.of(
    List<CartLine> lines, {
    double discountRate = 0,
    DeliveryMethod method = DeliveryMethod.standard,
  }) {
    double sum(Iterable<CartLine> of) =>
        toCents(of.fold<double>(0, (sum, line) => sum + line.total));
    final subtotal = sum(lines);
    final discount = toCents(
      sum(lines.where((l) => l.dropId == null)) * discountRate.clamp(0, 1),
    );
    final isFree =
        lines.isEmpty ||
        method == DeliveryMethod.standard &&
            subtotal - discount >= StorePolicy.freeShippingFrom;
    return CartSummary._(subtotal, discount, isFree ? 0 : method.fee);
  }

  final double subtotal;
  final double discount;
  final double shipping;

  double get total => toCents(subtotal - discount + shipping);

  /// Amount still missing for free standard delivery.
  double get untilFreeShipping {
    final missing = StorePolicy.freeShippingFrom - (subtotal - discount);
    return missing > 0 ? toCents(missing) : 0;
  }
}

/// Discount rate for [code], or null when the code is unknown.
double? promoRate(String code) =>
    StorePolicy.promoCodes[code.trim().toUpperCase()];

/// Why [line] cannot be bought right now, or null when it can.
String? lineProblem(CartLine line, Sneaker? shoe, DateTime now) {
  if (shoe == null) return 'No longer available';
  if (line.isExpiredAt(now)) return 'Reservation expired';
  final left = shoe.availableAt(line.size, now);
  if (left == 0) return 'Sold out in this size';
  if (left < line.quantity) return 'Only $left left';
  return null;
}
