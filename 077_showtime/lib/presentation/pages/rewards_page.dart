import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../widgets/office_view.dart';
import 'ticket_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rewards')),
    body: CollectionView<Reward>(
      builder: (context, rewards) {
        final office = context.watchOffice();
        final balance = office.loyalty.balance;
        final history = office.tickets.where((t) => !t.isCancelled).toList()
          ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
        final sorted = [...rewards]
          ..sort((a, b) => a.points.compareTo(b.points));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _MemberCard(loyalty: office.loyalty),
            const SectionHeader('Spend points'),
            Text(
              'Choose a reward at checkout.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            for (final reward in sorted)
              _RewardRow(reward: reward, balance: balance),
            const SectionHeader('Points history'),
            for (final ticket in history.take(10))
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => context.push<void>(TicketPage(id: ticket.id)),
                title: Text(office.movie(ticket.movieId)?.title ?? 'Film'),
                subtitle: Text(Fmt.date(ticket.bookedAt)),
                trailing: Text(
                  '+${ticket.pointsEarned}'
                  '${ticket.pointsSpent > 0 ? '  -${ticket.pointsSpent}' : ''}',
                  style: context.text.titleSmall,
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.loyalty});

  final Loyalty loyalty;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tier = loyalty.tier(now);
    final next = tier.next;
    final earned = loyalty.earnedInYear(now);
    final name = context.watch<AccountCubit>().state.user?.name ?? '';
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: switch (tier) {
            Tier.member => const [Color(0xFF7C3AED), Color(0xFF3B1A7A)],
            Tier.silver => const [Color(0xFF8C93A8), Color(0xFF3E4458)],
            Tier.gold => const [Color(0xFFD08A1D), Color(0xFF6B3F08)],
          },
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: context.text.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  tier.label,
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Text(
              Fmt.number(loyalty.balance),
              style: context.text.displayMedium?.copyWith(color: Colors.white),
            ),
            const Text('points to spend'),
            const SizedBox(height: 20),
            if (next != null) ...[
              LinearProgressIndicator(
                value: (earned / next.threshold).clamp(0, 1),
                minHeight: 7,
                borderRadius: BorderRadius.circular(7),
                color: Colors.white,
                backgroundColor: Colors.white24,
              ),
              const SizedBox(height: 8),
              Text(
                '${Fmt.number(next.threshold - earned)} more points this year '
                'for ${next.label}: ${next.multiplier}x points'
                '${next.waivesFees ? ' and no fees' : ''}',
              ),
            ] else
              const Text('Top tier: 1.5x points and no booking fees'),
          ],
        ),
      ),
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({required this.reward, required this.balance});

  final Reward reward;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final missing = reward.points - balance;
    final tone = missing <= 0 ? context.amber : context.colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: tone.withValues(alpha: 0.15),
            child: Icon(
              reward.kind == RewardKind.ticket
                  ? Icons.confirmation_number_rounded
                  : Icons.fastfood_rounded,
              color: tone,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reward.name, style: context.text.titleMedium),
                Text(
                  missing <= 0
                      ? reward.detail
                      : '${Fmt.number(missing)} points to go',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            Fmt.number(reward.points),
            style: context.text.titleMedium?.copyWith(color: tone),
          ),
        ],
      ),
    );
  }
}
