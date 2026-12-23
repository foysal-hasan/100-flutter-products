import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import '../salon.dart';
import '../widgets/petal_art.dart';
import 'gift_cards_page.dart';
import 'visit_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final spent = spentLastYear(salon.mine, DateTime.now());
    final activity =
        salon.mine
            .where(
              (v) => v.pointsEarned > 0 || (v.pointsSpent > 0 && v.keepsCredit),
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final wallet = salon.wallet.fold(0, (s, g) => s + g.balance(salon.visits));
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _TierCard(tier: salon.tier, spent: spent, points: salon.points),
          const SizedBox(height: Gap.md),
          AppCard(
            onTap: () => context.push<void>(const GiftCardsPage()),
            child: Row(
              spacing: Gap.md,
              children: [
                Icon(
                  Icons.card_giftcard_rounded,
                  color: context.colors.tertiary,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gift cards', style: context.text.titleMedium),
                      Text(
                        wallet == 0
                            ? 'Send one or add a code'
                            : '${money(wallet)} in your wallet',
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SectionHeader('What points buy'),
          for (final r in Reward.values)
            _RewardRow(reward: r, points: salon.points),
          const SectionHeader('Tiers'),
          Card(
            child: Column(
              children: [
                for (final t in Tier.values)
                  ListTile(
                    leading: Icon(
                      t.index <= salon.tier.index
                          ? Icons.local_florist_rounded
                          : Icons.local_florist_outlined,
                      color: context.colors.tertiary,
                    ),
                    title: Text(
                      t == Tier.petal
                          ? t.label
                          : '${t.label}, from ${money(t.fromCents)} a year',
                    ),
                    subtitle: Text(t.perk),
                  ),
              ],
            ),
          ),
          const SectionHeader('Points history'),
          if (activity.isEmpty) const Text('Your first visit earns points.'),
          for (final v in activity)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(v.title),
              subtitle: Text(Fmt.date(v.start)),
              trailing: Text(
                [
                  if (v.pointsSpent > 0 && v.keepsCredit) '-${v.pointsSpent}',
                  if (v.pointsEarned > 0) '+${v.pointsEarned}',
                ].join('  '),
                style: context.text.titleMedium,
              ),
              onTap: () => context.push<void>(VisitPage(id: v.id)),
            ),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.spent,
    required this.points,
  });

  final Tier tier;
  final int spent;
  final int points;

  @override
  Widget build(BuildContext context) {
    final next = tier.next;
    final progress = next == null
        ? 1.0
        : (spent - tier.fromCents) / (next.fromCents - tier.fromCents);
    final white = context.text.bodyMedium?.copyWith(color: Colors.white);
    return PetalArt(
      color: const Color(0xFF8A6A3B),
      seed: 21,
      radius: 26,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${tier.label} member',
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.local_florist_rounded, color: Colors.white),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              '$points',
              style: context.text.displayMedium?.copyWith(color: Colors.white),
            ),
            Text('points to spend', style: white),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 6,
                color: Colors.white,
                backgroundColor: Colors.white24,
              ),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              next == null
                  ? 'You reached our highest tier. Thank you.'
                  : '${money(next.fromCents - spent)} more this year to reach '
                        '${next.label}',
              style: white,
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.reward, required this.points});

  final Reward reward;
  final int points;

  @override
  Widget build(BuildContext context) {
    final ready = points >= reward.points;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: Row(
        spacing: Gap.lg,
        children: [
          ProgressRing(
            value: points / reward.points,
            size: 56,
            thickness: 5,
            color: context.colors.tertiary,
            child: ready
                ? const Icon(Icons.check_rounded, size: 20)
                : Text(
                    Fmt.percent(points / reward.points),
                    style: context.text.labelSmall,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${money(reward.cents)} off any visit',
                  style: context.text.titleMedium,
                ),
                Text(
                  ready
                      ? 'Ready. Apply it when you book.'
                      : '${reward.points - points} points to go',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          Text('${reward.points}', style: context.text.titleMedium),
        ],
      ),
    );
  }
}
