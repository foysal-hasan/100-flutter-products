import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../book_context.dart';
import '../widgets/result_tile.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  QuizMode? _mode;

  @override
  Widget build(BuildContext context) {
    final results = context.watchBook().results;
    final shown = results
        .where((r) => _mode == null || r.mode == _mode)
        .toList();
    final trend = [for (final r in shown.reversed) r.score / r.total * 100];
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz history')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ChoiceChips<QuizMode?>(
            values: const [null, ...QuizMode.values],
            selected: _mode,
            labelOf: (m) => m?.label ?? 'All',
            onSelected: (m) => setState(() => _mode = m),
          ),
          const SizedBox(height: 18),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.history_rounded,
              title: 'No results',
              message: 'You have not taken this kind of quiz yet.',
              actionLabel: _mode == null ? null : 'Show all',
              onAction: () => setState(() => _mode = null),
            )
          else ...[
            Text(
              Fmt.percent(trend.reduce((a, b) => a + b) / trend.length / 100),
              style: context.text.displaySmall,
            ),
            Text(
              'average over ${shown.length} ${shown.length == 1 ? 'quiz' : 'quizzes'}',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (trend.length > 2) ...[
              const SizedBox(height: 16),
              LineChart(
                values: trend,
                height: 90,
                labels: [
                  Fmt.dayMonth(shown.last.at),
                  Fmt.dayMonth(shown.first.at),
                ],
              ),
            ],
            const SizedBox(height: 14),
            for (final r in shown) ResultTile(result: r),
          ],
        ],
      ),
    );
  }
}
