import 'package:brewhouse/core/core.dart' show Equatable;

import 'coffee_pass.dart';
import 'gift.dart';
import 'loyalty.dart';
import 'pickup_order.dart';
import 'wallet.dart';

enum ActivityKind { order, reward, pass, gift, wallet }

/// An inbox entry computed from orders, the card, the pass and gifts.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.orderId,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String? orderId;

  @override
  List<Object?> get props => [id, kind, title, body, at, orderId];
}

const _lowBalance = 500;
const _passNotice = 5;

List<Activity> buildActivity({
  required List<PickupOrder> orders,
  required List<WalletEntry> wallet,
  required List<Gift> gifts,
  required CoffeePass? pass,
  required DateTime now,
}) {
  final byDate = [...orders]..sort((a, b) => a.placedAt.compareTo(b.placedAt));
  var stamps = 0;
  final rewards = <Activity>[];
  for (final o in byDate) {
    final before = stamps;
    stamps += Loyalty.earned(o) - Loyalty.spent(o);
    if (before < Loyalty.stampsPerReward && Loyalty.canRedeem(stamps)) {
      rewards.add(
        Activity(
          id: 'reward-${o.id}',
          kind: ActivityKind.reward,
          title: 'You unlocked a free drink',
          body: 'Use it on any cup in your bag.',
          at: o.placedAt,
        ),
      );
    }
  }
  final lastMove = wallet.isEmpty
      ? now
      : wallet.map((e) => e.at).reduce((a, b) => a.isAfter(b) ? a : b);
  return [
    for (final o in orders)
      if (o.stageAt(now) != OrderStage.collected)
        Activity(
          id: '${o.stageAt(now).name}-${o.id}',
          kind: ActivityKind.order,
          title: '${o.code}: ${o.stageAt(now).label.toLowerCase()}',
          body: o.cancelledAt == null
              ? 'At ${o.storeName}.'
              : 'Nothing was charged for this order.',
          at: o.cancelledAt ?? o.placedAt,
          orderId: o.id,
        ),
    ...rewards,
    for (final g in gifts)
      if (g.isIncoming && g.redeemProblem(now) == null)
        Activity(
          id: 'gift-${g.id}',
          kind: ActivityKind.gift,
          title: '${g.person} sent you a coffee',
          body: 'Redeem code ${g.code} in your wallet.',
          at: g.createdAt,
        ),
    if (pass != null &&
        pass.isActiveAt(now) &&
        pass.daysLeftAt(now) <= _passNotice)
      Activity(
        id: 'pass-${pass.id}',
        kind: ActivityKind.pass,
        title: '${pass.plan.title} ends in ${pass.daysLeftAt(now)} days',
        body: 'Renew it to keep your daily cup.',
        at: pass.endsAt.subtract(const Duration(days: _passNotice)),
      ),
    if (Wallet.balance(wallet) < _lowBalance)
      Activity(
        id: 'low-${lastMove.toIso8601String()}',
        kind: ActivityKind.wallet,
        title: 'Your Brew card is running low',
        body: 'Top up to skip paying at the counter.',
        at: lastMove,
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}
