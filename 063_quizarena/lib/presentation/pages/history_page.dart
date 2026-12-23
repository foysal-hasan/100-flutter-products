import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../widgets/game_tile.dart';

/// Every finished game with a filter by mode and a score trend.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  GameMode? _mode;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('History')),
    body: CollectionView<GameRecord>(
      empty: const EmptyState(
        icon: Icons.history_rounded,
        title: 'No games yet',
        message: 'Your finished rounds are kept here with every answer.',
      ),
      builder: (context, all) {
        final games =
            all.where((g) => _mode == null || g.mode == _mode).toList()
              ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
        final trend = games.take(12).toList().reversed.toList();
        final modes = {for (final g in all) g.mode};
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            ChoiceChips<GameMode?>(
              values: [
                null,
                for (final m in GameMode.values)
                  if (modes.contains(m)) m,
              ],
              selected: _mode,
              labelOf: (m) => m?.label ?? 'All',
              onSelected: (m) => setState(() => _mode = m),
            ),
            const SizedBox(height: 14),
            if (trend.length > 2) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Right answers, last ${trend.length} games',
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    LineChart(
                      height: 90,
                      color: context.colors.tertiary,
                      values: [for (final g in trend) g.accuracy * 100],
                      labels: [
                        Fmt.dayMonth(trend.first.playedAt),
                        Fmt.dayMonth(trend.last.playedAt),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            Card(
              child: Column(
                children: [for (final game in games) GameTile(game: game)],
              ),
            ),
          ],
        );
      },
    ),
  );
}
