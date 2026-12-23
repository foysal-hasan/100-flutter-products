import 'package:comicverse/core/core.dart';

import '../widgets/comic_cover.dart';
import '../widgets/library_view.dart';
import 'issue_page.dart';

/// Every finished issue, grouped by month, with ratings and notes.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  /// Minimum rating shown; zero shows everything.
  int _minimum = 0;

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final shown = library.history.where((r) => r.rating >= _minimum).toList();
    String? month;
    return Scaffold(
      appBar: AppBar(title: const Text('Reading log')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          ChoiceChips<int>(
            values: const [0, 3, 4, 5],
            selected: _minimum,
            labelOf: (v) => switch (v) {
              0 => 'All',
              5 => '5 stars',
              _ => '$v stars and up',
            },
            onSelected: (v) => setState(() => _minimum = v),
          ),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.menu_book_rounded,
              title: _minimum == 0 ? 'No finished issues' : 'No such ratings',
              message: _minimum == 0
                  ? 'Issues appear here when you reach the last page.'
                  : null,
              actionLabel: _minimum == 0 ? null : 'Clear filters',
              onAction: () => setState(() => _minimum = 0),
            ),
          for (final record in shown) ...[
            if (month != Fmt.pattern('MMMM y', record.finishedAt!))
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 4),
                child: Text(
                  month = Fmt.pattern('MMMM y', record.finishedAt!),
                  style: context.text.titleMedium,
                ),
              ),
            IssueRow(
              series: library.seriesOf(record.ref.seriesId)!,
              issue: record.ref.issue,
              subtitle: record.note.isEmpty
                  ? Fmt.weekday(record.finishedAt!)
                  : record.note,
              onTap: () => context.push<void>(IssuePage(ref: record.ref)),
              trailing: record.rating == 0
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${record.rating}',
                          style: context.text.titleMedium,
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 20,
                          color: Color(0xFFF5A524),
                        ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
