import 'package:plantora/core/core.dart';

import 'product.dart';
import 'store_policy.dart';

/// One product and pot size in the basket.
class CartLine extends Entity {
  const CartLine({
    required this.id,
    required this.productId,
    required this.name,
    required this.variant,
    required this.unitPrice,
    required this.isPlant,
    this.potCm,
    this.quantity = 1,
  });

  static const maxQuantity = 10;

  @override
  final String id;
  final String productId;
  final String name;
  final String variant;
  final double unitPrice;
  final bool isPlant;

  /// Pot diameter for plants.
  final int? potCm;
  final int quantity;

  double get total => unitPrice * quantity;

  CartLine copyWith({int? quantity}) => CartLine(
    id: id,
    productId: productId,
    name: name,
    variant: variant,
    unitPrice: unitPrice,
    isPlant: isPlant,
    potCm: potCm,
    quantity: (quantity ?? this.quantity).clamp(1, maxQuantity),
  );

  @override
  List<Object?> get props => [
    id,
    productId,
    name,
    variant,
    unitPrice,
    isPlant,
    potCm,
    quantity,
  ];
}

/// Price breakdown for a basket in whole cents.
class CartSummary {
  const CartSummary._(this.subtotal, this.discount, this.shipping);

  factory CartSummary.of(List<CartLine> lines, {double discountRate = 0}) {
    final subtotal = toCents(
      lines.fold<double>(0, (sum, line) => sum + line.total),
    );
    final discount = toCents(subtotal * discountRate.clamp(0, 1));
    final isFree =
        lines.isEmpty || subtotal - discount >= StorePolicy.freeShippingFrom;
    return CartSummary._(
      subtotal,
      discount,
      isFree ? 0 : StorePolicy.shippingFee,
    );
  }

  final double subtotal;
  final double discount;
  final double shipping;

  double get total => toCents(subtotal - discount + shipping);

  double get untilFreeShipping {
    final missing = StorePolicy.freeShippingFrom - (subtotal - discount);
    return missing > 0 ? toCents(missing) : 0;
  }
}

/// Discount rate for [code], or null when the code is unknown.
double? promoRate(String code) =>
    StorePolicy.promoCodes[code.trim().toUpperCase()];

/// Pieces of [product] in the basket across pot sizes.
int inCart(List<CartLine> lines, String productId) => lines
    .where((l) => l.productId == productId)
    .fold(0, (sum, l) => sum + l.quantity);

/// Why [line] cannot be bought right now, or null when it can.
String? lineProblem(CartLine line, List<CartLine> lines, Product? product) {
  if (product == null) return 'No longer available';
  if (product.stock == 0) return 'Out of stock';
  if (inCart(lines, line.productId) > product.stock) {
    return 'Only ${product.stock} left';
  }
  return null;
}
