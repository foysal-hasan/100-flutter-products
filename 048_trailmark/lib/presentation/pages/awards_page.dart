import 'package:trailmark/core/core.dart';

import '../../domain/hike.dart';

/// Trophies earned from the log and time-boxed challenges.
class AwardsPage extends StatelessWidget {
  const AwardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final hikes = context.watch<CollectionCubit<Hike>>().items;
    final now = DateTime.now();
    final stats = HikeStats(hikes, now);
    final earned = Trophy.values.where((t) => t.earned(stats)).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Awards')),
      body: CollectionView<Challenge>(
        builder: (context, challenges) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text('Challenges', style: context.text.titleLarge),
            const SizedBox(height: Gap.md),
            for (final c in challenges.where((c) => !c.isOver(now)))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ChallengeCard(challenge: c, hikes: hikes, now: now),
              ),
            if (challenges.any((c) => c.isOver(now) && c.joined))
              for (final c in challenges.where(
                (c) => c.isOver(now) && c.joined,
              ))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    c.isDone(hikes)
                        ? Icons.check_circle_rounded
                        : Icons.cancel_outlined,
                    color: c.isDone(hikes)
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                  title: Text(c.title),
                  subtitle: Text(
                    '${c.isDone(hikes) ? 'Completed' : 'Missed'}, ended '
                    '${Fmt.dayMonth(c.end)}',
                  ),
                ),
            SectionHeader('Trophies, $earned of ${Trophy.values.length}'),
            GridView.extent(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.98,
              children: [
                for (final t in Trophy.values)
                  _TrophyTile(trophy: t, stats: stats),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.hikes,
    required this.now,
  });

  final Challenge challenge;
  final List<Hike> hikes;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final value = challenge.value(hikes);
    final done = challenge.isDone(hikes);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(challenge.title, style: context.text.titleMedium),
                    Text(
                      done
                          ? 'Completed'
                          : '${challenge.daysLeft(now)} days left',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context
                    .read<CollectionCubit<Challenge>>()
                    .update(challenge.copyWith(joined: !challenge.joined)),
                child: Text(challenge.joined ? 'Leave' : 'Join'),
              ),
            ],
          ),
          if (challenge.joined) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (value / challenge.target).clamp(0, 1),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: context.colors.tertiary,
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: 8),
            Text(
              '${Fmt.number(value, decimals: value % 1 == 0 ? 0 : 1)} of '
              '${Fmt.number(challenge.target)} ${challenge.kind.unit}',
              style: context.text.titleSmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _TrophyTile extends StatelessWidget {
  const _TrophyTile({required this.trophy, required this.stats});

  final Trophy trophy;
  final HikeStats stats;

  @override
  Widget build(BuildContext context) {
    final earned = trophy.earned(stats);
    final tone = earned
        ? context.colors.tertiary
        : context.colors.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            value: trophy.progress(stats),
            size: 66,
            thickness: 5,
            color: tone,
            child: Icon(trophy.icon, color: tone, size: 28),
          ),
          const SizedBox(height: 10),
          Text(trophy.title, style: context.text.titleSmall),
          Text(
            trophy.goal,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
