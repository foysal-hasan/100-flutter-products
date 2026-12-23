import 'package:forkful/core/core.dart' show Entity;

import 'cart.dart';

enum VoucherKind { percent, fixed, freeDelivery }

class Voucher extends Entity {
  const Voucher({
    required this.id,
    required this.code,
    required this.title,
    required this.kind,
    required this.expiresAt,
    this.value = 0,
    this.cap,
    this.minSpend = 0,
    this.cuisine,
    this.pointsCost = 0,
    this.usedAt,
  });

  @override
  final String id;
  final String code;
  final String title;
  final VoucherKind kind;

  /// Percent for [VoucherKind.percent], otherwise cents.
  final int value;

  /// Highest discount in cents for percentage vouchers.
  final int? cap;
  final int minSpend;

  /// Restricts the voucher to one cuisine.
  final String? cuisine;

  /// Points spent to unlock it, zero for promotions.
  final int pointsCost;
  final DateTime expiresAt;
  final DateTime? usedAt;

  bool isActive(DateTime now) => usedAt == null && now.isBefore(expiresAt);

  int discount(int subtotal, int delivery) => switch (kind) {
    VoucherKind.percent => (subtotal * value / 100).round().clamp(
      0,
      cap ?? subtotal,
    ),
    VoucherKind.fixed => value.clamp(0, subtotal),
    VoucherKind.freeDelivery => delivery,
  };

  /// Why the voucher cannot be applied to [cart], or null when it can.
  String? problemFor(Cart cart, DateTime now) {
    if (usedAt != null) return 'Already used';
    if (!now.isBefore(expiresAt)) return 'Expired';
    if (cart.isEmpty) return 'Add dishes first';
    if (cuisine != null && cart.restaurant?.cuisine != cuisine) {
      return 'Only for $cuisine';
    }
    if (cart.subtotal < minSpend) {
      final missing = (minSpend - cart.subtotal) / 100;
      return 'Add \$${missing.toStringAsFixed(2)} more to use';
    }
    return null;
  }

  Voucher markUsed(DateTime? at) => Voucher(
    id: id,
    code: code,
    title: title,
    kind: kind,
    value: value,
    cap: cap,
    minSpend: minSpend,
    cuisine: cuisine,
    pointsCost: pointsCost,
    expiresAt: expiresAt,
    usedAt: at,
  );

  @override
  List<Object?> get props => [
    id,
    code,
    title,
    kind,
    value,
    cap,
    minSpend,
    cuisine,
    pointsCost,
    expiresAt,
    usedAt,
  ];
}
