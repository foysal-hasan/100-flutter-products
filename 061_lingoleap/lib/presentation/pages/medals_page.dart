import 'package:lingoleap/core/core.dart';

import '../../domain/rewards.dart';
import '../study_context.dart';
import '../widgets/medal_tile.dart';
import '../widgets/quest_tile.dart';

class MedalsPage extends StatelessWidget {
  const MedalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final medals = context.watchMedals;
    final earned = medals.fold(0, (sum, m) => sum + m.level);
    final total = medals.fold(0, (sum, m) => sum + m.medal.tiers.length);
    return Scaffold(
      appBar: AppBar(title: const Text('Medals')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            '$earned of $total levels reached. Each new level is worth '
            '${MedalProgress.gemsPerTier} gems.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          for (final medal in medals)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MedalRow(progress: medal),
            ),
        ],
      ),
    );
  }
}

class _MedalRow extends StatelessWidget {
  const _MedalRow({required this.progress});

  final MedalProgress progress;

  @override
  Widget build(BuildContext context) {
    final learner = context.watchLearner;
    final open = learner == null ? const <int>[] : progress.unclaimed(learner);
    return AppCard(
      child: Row(
        spacing: 14,
        children: [
          MedalIcon(progress: progress, size: 60),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(progress.medal.title, style: context.text.titleMedium),
                Text(
                  progress.medal.description,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress.ratio,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: medalColor(context, progress.level.clamp(1, 4)),
                  backgroundColor: context.colors.outlineVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  progress.isMaxed
                      ? 'Highest level reached'
                      : '${progress.value} of ${progress.nextTier} for level ${progress.level + 1}',
                  style: context.text.labelMedium,
                ),
                if (open.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ClaimButton(
                    rewardId: progress.rewardId(open.first),
                    gems: MedalProgress.gemsPerTier,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
