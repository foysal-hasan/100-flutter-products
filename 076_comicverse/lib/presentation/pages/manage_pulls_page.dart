import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../widgets/library_view.dart';

/// Every series with a pull switch, subscribed ones first.
class ManagePullsPage extends StatefulWidget {
  const ManagePullsPage({super.key});

  @override
  State<ManagePullsPage> createState() => _ManagePullsPageState();
}

class _ManagePullsPageState extends State<ManagePullsPage> {
  String _query = '';

  /// Order fixed on entry so rows do not jump when toggled.
  late final Set<String> _pulledFirst = {
    for (final s in context.read<CollectionCubit<Series>>().items)
      if (s.onPullList) s.id,
  };

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    int rank(Series s) => _pulledFirst.contains(s.id) ? 0 : 1;
    final shown =
        library.series
            .where(
              (s) =>
                  s.title.toLowerCase().contains(_query.trim().toLowerCase()),
            )
            .toList()
          ..sort((a, b) {
            final byRank = rank(a).compareTo(rank(b));
            return byRank != 0 ? byRank : a.title.compareTo(b.title);
          });
    return Scaffold(
      appBar: AppBar(title: const Text('Series you pull')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(
              hint: 'Find a series',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No series found',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const Divider(indent: 16),
                    itemBuilder: (context, i) => _PullSwitch(series: shown[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PullSwitch extends StatelessWidget {
  const _PullSwitch({required this.series});

  final Series series;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(series.title),
    subtitle: Text(
      '${series.cadenceDays == 14 ? 'Every two weeks' : 'Every four weeks'}, '
      '${Fmt.money(series.priceCents / 100)}\n'
      'Next on ${Fmt.dayMonth(series.releaseDate(series.issuesOut(DateTime.now()) + 1))}',
    ),
    isThreeLine: true,
    value: series.onPullList,
    onChanged: (_) => LibraryActions.of(context).togglePull(series),
  );
}
