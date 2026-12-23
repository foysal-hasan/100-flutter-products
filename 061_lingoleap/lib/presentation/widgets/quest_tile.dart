import 'package:lingoleap/core/core.dart';

import '../../domain/rewards.dart';
import '../cubits/learner_cubit.dart';
import '../study_context.dart';
import 'palette.dart';

/// Gem amount button, or a tick once collected.
class ClaimButton extends StatelessWidget {
  const ClaimButton({super.key, required this.rewardId, required this.gems});

  final String rewardId;
  final int gems;

  @override
  Widget build(BuildContext context) {
    final isClaimed = context.watchLearner?.claimed.contains(rewardId) ?? false;
    if (isClaimed) {
      return Icon(
        Icons.check_circle_rounded,
        color: context.colors.primary,
        semanticLabel: 'Collected',
      );
    }
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: gemColor,
        foregroundColor: const Color(0xFF06213D),
      ),
      onPressed: () {
        context.read<LearnerCubit>().claim(rewardId, gems);
      },
      icon: const Icon(Icons.diamond_rounded, size: 16),
      label: Text('Collect $gems'),
    );
  }
}

class QuestTile extends StatelessWidget {
  const QuestTile({super.key, required this.quest});

  final Quest quest;

  @override
  Widget build(BuildContext context) {
    final shown = quest.progress.clamp(0, quest.goal.target);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(quest.goal.title, style: context.text.titleSmall),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: quest.ratio,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(10),
                        color: context.colors.tertiary,
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ),
                    Text(
                      '$shown/${quest.goal.target}',
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          if (quest.isComplete)
            ClaimButton(rewardId: quest.rewardId, gems: quest.goal.gems)
          else
            Pill(
              '${quest.goal.gems}',
              icon: Icons.diamond_rounded,
              color: gemColor,
            ),
        ],
      ),
    );
  }
}
