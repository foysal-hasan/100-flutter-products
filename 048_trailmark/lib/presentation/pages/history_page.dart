import 'package:trailmark/core/core.dart';

import '../../domain/hike.dart';
import '../widgets/hike_row.dart';

enum _Order {
  newest('Newest'),
  longest('Longest'),
  climb('Most climb');

  const _Order(this.label);

  final String label;
}

/// Complete log with search and sorting.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _search = TextEditingController();
  _Order _order = _Order.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('All hikes')),
    body: CollectionView<Hike>(
      builder: (context, all) {
        final hikes = all.where((h) => h.matches(_search.text)).toList()
          ..sort(
            (a, b) => switch (_order) {
              _Order.newest => b.date.compareTo(a.date),
              _Order.longest => b.km.compareTo(a.km),
              _Order.climb => b.gain.compareTo(a.gain),
            },
          );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            SearchField(
              controller: _search,
              hint: 'Search trails and notes',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<_Order>(
              values: _Order.values,
              selected: _order,
              labelOf: (o) => o.label,
              onSelected: (o) => setState(() => _order = o),
            ),
            const SizedBox(height: Gap.sm),
            if (hikes.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching hikes',
                  actionLabel: 'Clear search',
                  onAction: () => setState(_search.clear),
                ),
              ),
            for (final (i, h) in hikes.indexed) ...[
              if (_order == _Order.newest &&
                  (i == 0 || hikes[i - 1].date.month != h.date.month))
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 4),
                  child: Text(
                    Fmt.pattern('MMMM y', h.date),
                    style: context.text.titleSmall,
                  ),
                ),
              HikeRow(hike: h),
            ],
          ],
        );
      },
    ),
  );
}
