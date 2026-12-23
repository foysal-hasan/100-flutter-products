import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../widgets/copy_tile.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'history_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final now = DateTime.now();
    final weeks = library.readPerWeek(8, now);
    final start = weekStart(now);
    final genres = library.readByGenre.entries.toList();
    final rated = library.records.where((r) => r.rating > 0).toList();
    final best = [...library.copies]
      ..sort((a, b) => library.valueOf(b).compareTo(library.valueOf(a)));
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: InkPanel(
                  onTap: () => context.push<void>(const HistoryPage()),
                  child: Figure(
                    label: 'issues read',
                    value: '${library.history.length}',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkPanel(
                  child: Figure(
                    label: 'average rating',
                    value: rated.isEmpty
                        ? 'None yet'
                        : (rated.fold<int>(0, (s, r) => s + r.rating) /
                                  rated.length)
                              .toStringAsFixed(1),
                  ),
                ),
              ),
            ],
          ),
          CaptionHeader(
            'Read per week',
            actionLabel: 'Reading log',
            onAction: () => context.push<void>(const HistoryPage()),
          ),
          InkPanel(
            child: BarChart(
              height: 170,
              highlight: 7,
              format: (v) => v.toStringAsFixed(0),
              points: [
                for (final (i, count) in weeks.indexed)
                  ChartPoint(
                    i == 7
                        ? 'Now'
                        : Fmt.pattern(
                            'd/M',
                            DateTime(
                              start.year,
                              start.month,
                              start.day - (7 - i) * 7,
                            ),
                          ),
                    count.toDouble(),
                  ),
              ],
            ),
          ),
          if (genres.isNotEmpty) ...[
            const CaptionHeader('What you read'),
            InkPanel(
              child: Column(
                spacing: 12,
                children: [
                  for (final genre in genres)
                    Row(
                      children: [
                        SizedBox(width: 70, child: Text(genre.key)),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: genre.value / genres.first.value,
                            minHeight: 14,
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                        SizedBox(
                          width: 30,
                          child: Text(
                            '${genre.value}',
                            textAlign: TextAlign.end,
                            style: context.text.labelLarge,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
          if (best.isNotEmpty) ...[
            const CaptionHeader('Most valuable copies'),
            for (final copy in best.take(5))
              CopyTile(library: library, copy: copy),
          ],
        ],
      ),
    );
  }
}
