import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/rewards.dart';
import '../../domain/voucher.dart';
import '../formatting.dart';
import 'offers_page.dart';
import 'order_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  Future<void> _redeem(BuildContext context, RewardTier tier) async {
    final vouchers = context.read<CollectionCubit<Voucher>>();
    final confirmed = await context.confirm(
      title: 'Redeem ${tier.points} points?',
      message: '${tier.title}, valid for ${Rewards.voucherLife.inDays} days.',
      action: 'Redeem',
    );
    if (!confirmed) return;
    final saved = await vouchers.add(
      Rewards.redeem(tier, id: newId(), now: Clock.now()),
    );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${tier.title} added to your offers'),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => context.push<void>(const OffersPage()),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final orders = context.watch<CollectionCubit<FoodOrder>>().items;
    final rewards = Rewards.from(
      orders,
      context.watch<CollectionCubit<Voucher>>().items,
      now,
    );
    final earning =
        orders
            .where((o) => o.stageAt(now) == OrderStage.delivered)
            .where((o) => Rewards.pointsFor(o) > 0)
            .toList()
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _BalanceCard(rewards: rewards),
          const SectionHeader('Spend your points'),
          for (final tier in RewardTier.all)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _TierCard(
                tier: tier,
                balance: rewards.balance,
                onRedeem: rewards.canRedeem(tier)
                    ? () => _redeem(context, tier)
                    : null,
              ),
            ),
          const SectionHeader('Recently earned'),
          for (final order in earning.take(8))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(order.restaurantName),
              subtitle: Text(dayLabel(order.placedAt)),
              trailing: Text(
                '+${Rewards.pointsFor(order)}',
                style: context.text.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              onTap: () => context.push<void>(OrderPage(id: order.id)),
            ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.rewards});

  final Rewards rewards;

  @override
  Widget build(BuildContext context) {
    final next = rewards.next;
    final ink = context.colors.onPrimary;
    return AppCard(
      color: context.colors.primary,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Fmt.number(rewards.balance),
                  style: context.text.displayMedium?.copyWith(color: ink),
                ),
                Text(
                  'points to spend',
                  style: context.text.titleSmall?.copyWith(color: ink),
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  next == null
                      ? 'Every reward is unlocked'
                      : '${next.points - rewards.balance} more for '
                            '${next.title}',
                  style: context.text.bodySmall?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          ProgressRing(
            size: 84,
            thickness: 9,
            color: ink,
            value: next == null ? 1 : rewards.balance / next.points,
            child: Icon(Icons.stars_rounded, color: ink, size: 32),
          ),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.balance,
    required this.onRedeem,
  });

  final RewardTier tier;
  final int balance;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(
          onRedeem == null ? Icons.lock_outline_rounded : Icons.redeem_rounded,
          color: onRedeem == null
              ? context.colors.onSurfaceVariant
              : context.colors.primary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Text(tier.title, style: context.text.titleSmall),
              LinearProgressIndicator(
                minHeight: 5,
                borderRadius: BorderRadius.circular(9),
                color: context.colors.tertiary,
                backgroundColor: context.colors.outlineVariant,
                value: (balance / tier.points).clamp(0.0, 1.0),
              ),
              Text(
                '${tier.points} points',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        TextButton(onPressed: onRedeem, child: const Text('Redeem')),
      ],
    ),
  );
}
