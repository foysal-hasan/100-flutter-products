import 'food_order.dart';
import 'voucher.dart';

class RewardTier {
  const RewardTier(this.points, this.title, this.kind, this.value);

  final int points;
  final String title;
  final VoucherKind kind;
  final int value;

  static const all = [
    RewardTier(80, 'Free delivery', VoucherKind.freeDelivery, 0),
    RewardTier(150, r'$5 off', VoucherKind.fixed, 500),
    RewardTier(280, r'$10 off', VoucherKind.fixed, 1000),
    RewardTier(500, r'$20 off', VoucherKind.fixed, 2000),
  ];
}

/// Loyalty balance, always derived from orders and redeemed vouchers.
class Rewards {
  const Rewards({required this.earned, required this.spent});

  /// One point per whole dollar of food on delivered orders, less refunds.
  factory Rewards.from(
    List<FoodOrder> orders,
    List<Voucher> vouchers,
    DateTime now,
  ) => Rewards(
    earned: orders
        .where((o) => o.stageAt(now) == OrderStage.delivered)
        .fold(0, (sum, o) => sum + pointsFor(o)),
    spent: vouchers.fold(0, (sum, v) => sum + v.pointsCost),
  );

  static int pointsFor(FoodOrder order) =>
      (order.subtotal - order.discount - order.refunded).clamp(0, 1 << 31) ~/
      100;

  static const voucherLife = Duration(days: 30);

  final int earned;
  final int spent;

  int get balance => (earned - spent).clamp(0, 1 << 31);

  RewardTier? get next =>
      RewardTier.all.where((t) => t.points > balance).firstOrNull;

  bool canRedeem(RewardTier tier) => balance >= tier.points;

  static Voucher redeem(
    RewardTier tier, {
    required String id,
    required DateTime now,
  }) => Voucher(
    id: id,
    code: 'POINTS${tier.points}',
    title: tier.title,
    kind: tier.kind,
    value: tier.value,
    pointsCost: tier.points,
    expiresAt: now.add(voucherLife),
  );
}
