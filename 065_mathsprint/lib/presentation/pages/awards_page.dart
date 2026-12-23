import 'package:mathsprint/core/core.dart';

import '../../domain/coach.dart';
import '../train_context.dart';
import '../widgets/award_icon.dart';

class AwardsPage extends StatelessWidget {
  const AwardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watchPlayer;
    final awards = player == null
        ? const <AwardProgress>[]
        : awardsFor(player, context.watchRuns, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Awards')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: awards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final progress = awards[i];
          return AppCard(
            child: Row(
              spacing: 16,
              children: [
                AwardIcon(progress: progress, size: 62),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.award.title,
                        style: context.text.titleMedium,
                      ),
                      Text(
                        progress.award.description,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: progress.ratio,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(3),
                        backgroundColor: context.colors.outlineVariant,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        progress.isMaxed
                            ? 'Gold reached'
                            : '${progress.value} of ${progress.target}',
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
