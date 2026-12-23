import 'package:quizarena/core/core.dart';

import '../../domain/player.dart';
import '../arena_context.dart';
import '../cubits/player_cubit.dart';
import '../widgets/category_style.dart';
import '../widgets/game_controls.dart';

/// Lifelines paid with coins won in games.
class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watchPlayer;
    return Scaffold(
      appBar: AppBar(title: const Text('Shop')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          AppCard(
            child: Row(
              spacing: 14,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFEAB308),
                  size: 48,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${player.coins} coins',
                        style: context.text.headlineSmall,
                      ),
                      Text(
                        'Two for each right answer, 20 extra for the daily '
                        'challenge.',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Lifelines'),
          for (final lifeline in Lifeline.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LifelineCard(lifeline: lifeline, player: player),
            ),
          const SizedBox(height: 8),
          Text(
            'Each lifeline works once per game. Duels and the daily challenge '
            'are played without them.',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LifelineCard extends StatelessWidget {
  const _LifelineCard({required this.lifeline, required this.player});

  final Lifeline lifeline;
  final Player player;

  @override
  Widget build(BuildContext context) {
    final blocked = player.blockReason(lifeline);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: arenaPurple,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(lifelineIcon(lifeline), color: coinColor, size: 28),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lifeline.label}  x${player.stockOf(lifeline)}',
                  style: context.text.titleMedium,
                ),
                Text(
                  blocked ?? lifeline.description,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 42),
              backgroundColor: coinColor,
              foregroundColor: const Color(0xFF2A0F4A),
            ),
            onPressed: blocked != null
                ? null
                : () => context.read<PlayerCubit>().change(
                    (p) => p.buy(lifeline),
                  ),
            child: Text('${lifeline.price}'),
          ),
        ],
      ),
    );
  }
}
