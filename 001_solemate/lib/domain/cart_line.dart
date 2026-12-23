import 'package:solemate/core/core.dart';

/// One product and size in the cart.
class CartLine extends Entity {
  const CartLine({
    required this.id,
    required this.productId,
    required this.name,
    required this.size,
    required this.unitPrice,
    this.quantity = 1,
    this.dropId,
    this.reservedUntil,
  });

  static const maxQuantity = 5;

  static String idFor(String productId, int size) => '$productId-$size';

  @override
  final String id;
  final String productId;
  final String name;

  /// EU size.
  final int size;
  final double unitPrice;
  final int quantity;

  /// Set for pairs bought through a drop, which are limited to one.
  final String? dropId;

  /// A drop pair has to be bought before this moment.
  final DateTime? reservedUntil;

  double get total => unitPrice * quantity;

  bool isExpiredAt(DateTime now) =>
      reservedUntil != null && !now.isBefore(reservedUntil!);

  CartLine copyWith({int? quantity}) => CartLine(
    id: id,
    productId: productId,
    name: name,
    size: size,
    unitPrice: unitPrice,
    quantity: (quantity ?? this.quantity).clamp(
      1,
      dropId == null ? maxQuantity : 1,
    ),
    dropId: dropId,
    reservedUntil: reservedUntil,
  );

  @override
  List<Object?> get props => [
    id,
    productId,
    name,
    size,
    unitPrice,
    quantity,
    dropId,
    reservedUntil,
  ];
}
