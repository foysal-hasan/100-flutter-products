import 'package:salonly/core/core.dart';

import 'visit.dart';

enum Tier {
  petal('Petal', 0, 1, 'One point for every dollar'),
  rose('Rose', 30000, 1.25, '25% more points and priority on waitlists'),
  gold('Gold', 80000, 1.5, '50% more points and a birthday treatment');

  const Tier(this.label, this.fromCents, this.multiplier, this.perk);

  final String label;

  /// Spending over twelve months that unlocks the tier.
  final int fromCents;
  final double multiplier;
  final String perk;

  Tier? get next =>
      index == Tier.values.length - 1 ? null : Tier.values[index + 1];
}

enum Reward {
  small(200, 2000),
  medium(450, 5000),
  large(800, 10000);

  const Reward(this.points, this.cents);

  final int points;
  final int cents;
}

class GiftCard extends Entity {
  const GiftCard({
    required this.id,
    required this.cents,
    required this.to,
    required this.from,
    required this.boughtAt,
    this.message = '',
    this.isMine = false,
  });

  /// The code printed on the card.
  @override
  final String id;
  final int cents;
  final String to;
  final String from;
  final String message;
  final DateTime boughtAt;

  /// Added to the signed-in guest's wallet.
  final bool isMine;

  GiftCard claimed() => GiftCard(
    id: id,
    cents: cents,
    to: to,
    from: from,
    message: message,
    boughtAt: boughtAt,
    isMine: true,
  );

  /// Remaining value; cancelled visits give their share back.
  int balance(List<Visit> visits) =>
      cents -
      visits
          .where((v) => v.giftCode == id && v.keepsCredit)
          .fold(0, (sum, v) => sum + v.giftCents);

  @override
  List<Object?> get props => [id, cents, to, from, message, boughtAt, isMine];
}

/// Points earned minus points spent on visits that went ahead or still may.
int pointsBalance(List<Visit> mine) => mine.fold(
  0,
  (sum, v) => sum + v.pointsEarned - (v.keepsCredit ? v.pointsSpent : 0),
);

int spentLastYear(List<Visit> mine, DateTime now) => mine
    .where(
      (v) =>
          v.status == VisitStatus.completed &&
          now.difference(v.start).inDays < 365,
    )
    .fold(0, (sum, v) => sum + v.subtotal - v.rewardCents);

Tier tierFor(int spentCents) =>
    Tier.values.lastWhere((t) => spentCents >= t.fromCents);

/// Points for a visit: whole dollars paid after rewards, times the tier.
int pointsFor(Visit v, Tier tier) =>
    ((v.subtotal - v.rewardCents) / 100 * tier.multiplier).floor();

/// Price of a booking after a reward and a gift card, in that order.
class Quote {
  Quote({
    required this.lines,
    this.reward,
    GiftCard? giftCard,
    int giftBalance = 0,
  }) : giftCode = giftCard?.id ?? '',
       _giftBalance = giftCard == null ? 0 : giftBalance;

  final List<VisitLine> lines;
  final Reward? reward;
  final String giftCode;
  final int _giftBalance;

  int get subtotal => lines.fold(0, (sum, l) => sum + l.cents);
  int get minutes => lines.fold(0, (sum, l) => sum + l.minutes);
  int get rewardCents => (reward?.cents ?? 0).clamp(0, subtotal);
  int get giftCents => _giftBalance.clamp(0, subtotal - rewardCents);
  int get total => subtotal - rewardCents - giftCents;
}
