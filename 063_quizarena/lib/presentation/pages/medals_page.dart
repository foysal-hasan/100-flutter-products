import 'package:quizarena/core/core.dart';

import '../../domain/career.dart';
import '../arena_context.dart';
import '../cubits/player_cubit.dart';
import '../widgets/category_style.dart';
import '../widgets/medal_icon.dart';

class MedalsPage extends StatelessWidget {
  const MedalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final medals = context.watchMedals;
    return Scaffold(
      appBar: AppBar(title: const Text('Medals')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: medals.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _MedalRow(progress: medals[i]),
      ),
    );
  }
}

class _MedalRow extends StatelessWidget {
  const _MedalRow({required this.progress});

  final MedalProgress progress;

  @override
  Widget build(BuildContext context) {
    final open = progress.unclaimedLevel(context.watchPlayer);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      child: Row(
        spacing: 14,
        children: [
          MedalIcon(progress: progress, size: 64),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(progress.medal.title, style: context.text.titleMedium),
                Text(progress.medal.description, style: muted),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress.ratio,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(7),
                  color: context.colors.tertiary,
                  backgroundColor: context.colors.outlineVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  progress.isMaxed
                      ? 'Highest level'
                      : '${progress.value} of ${progress.target} for level '
                            '${progress.level + 1}',
                  style: context.text.labelMedium,
                ),
                if (open != null) ...[
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      backgroundColor: coinColor,
                      foregroundColor: const Color(0xFF2A0F4A),
                    ),
                    onPressed: () => context.read<PlayerCubit>().change(
                      (p) => p.claim(
                        progress.rewardId(open),
                        MedalProgress.coinsPerTier,
                      ),
                    ),
                    icon: const Icon(Icons.monetization_on_rounded, size: 18),
                    label: const Text('Collect ${MedalProgress.coinsPerTier}'),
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
