import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/reading.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';

/// Reading history grouped by day, with search and removal.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _query = '';

  Future<void> _clear() async {
    final cubit = context.store<Reading>();
    final confirmed = await context.confirm(
      title: 'Clear reading history?',
      message: 'Your streak, minutes and news diet start again from zero.',
      action: 'Clear history',
    );
    if (!confirmed) return;
    for (final reading in [...cubit.items]) {
      await cubit.remove(reading.id);
    }
  }

  static String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (day.isSameDay(now)) return 'Today';
    if (day.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.weekday(day);
  }

  @override
  Widget build(BuildContext context) {
    final articles = {for (final a in context.all<Article>()) a.id: a};
    final readings = [...context.all<Reading>()]
      ..sort((a, b) => b.at.compareTo(a.at));
    final log = context.readingLog;
    final days = <DateTime, List<(Reading, Article)>>{};
    for (final r in readings) {
      final article = articles[r.articleId];
      if (article == null ||
          (_query.trim().isNotEmpty && !article.matches(_query))) {
        continue;
      }
      days.putIfAbsent(r.at.dateOnly, () => []).add((r, article));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Clear history',
            onPressed: readings.isEmpty ? null : _clear,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: readings.isEmpty
          ? const EmptyState(
              icon: Icons.history_rounded,
              title: 'No history yet',
              message: 'Stories you open will be listed here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                SearchField(
                  hint: 'Search your history',
                  onChanged: (q) => setState(() => _query = q),
                ),
                if (days.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Not in your history',
                  ),
                for (final MapEntry(key: day, value: entries)
                    in days.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.xl),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _dayLabel(day),
                            style: context.text.titleLarge,
                          ),
                        ),
                        Text('${log.minutesOn(day).ceil()} min'),
                      ],
                    ),
                  ),
                  for (final (reading, article) in entries)
                    ArticleRow(
                      article,
                      reason:
                          '${Fmt.time(reading.at)} · '
                          '${(reading.progress * 100).round()}% read',
                      trailing: IconButton(
                        tooltip: 'Remove from history',
                        onPressed: () => context.removeWithUndo(
                          reading,
                          'Removed from history',
                        ),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}
