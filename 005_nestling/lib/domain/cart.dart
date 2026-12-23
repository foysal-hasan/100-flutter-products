import 'package:nestling/core/core.dart';

/// Rounds an amount to whole cents.
double toCents(double amount) => (amount * 100).round() / 100;

/// One piece and finish in the cart.
class CartLine extends Entity {
  const CartLine({
    required this.id,
    required this.furnitureId,
    required this.name,
    required this.finish,
    required this.unitPrice,
    required this.weightKg,
    required this.assemblyMinutes,
    required this.leadDays,
    this.quantity = 1,
  });

  static const maxQuantity = 12;

  static String idFor(String furnitureId, String finish) =>
      '$furnitureId-${finish.toLowerCase()}';

  @override
  final String id;
  final String furnitureId;
  final String name;
  final String finish;
  final double unitPrice;
  final int weightKg;
  final int assemblyMinutes;
  final int leadDays;
  final int quantity;

  double get total => unitPrice * quantity;

  CartLine copyWith({int? quantity}) => CartLine(
    id: id,
    furnitureId: furnitureId,
    name: name,
    finish: finish,
    unitPrice: unitPrice,
    weightKg: weightKg,
    assemblyMinutes: assemblyMinutes,
    leadDays: leadDays,
    quantity: (quantity ?? this.quantity).clamp(1, maxQuantity),
  );

  @override
  List<Object?> get props => [
    id,
    furnitureId,
    name,
    finish,
    unitPrice,
    weightKg,
    assemblyMinutes,
    leadDays,
    quantity,
  ];
}
