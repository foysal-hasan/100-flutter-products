import 'package:comicverse/core/core.dart';

import '../../domain/browse_query.dart';
import '../../domain/library.dart';
import '../widgets/comic_cover.dart';
import '../widgets/library_view.dart';
import 'series_page.dart';

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  final _search = TextEditingController();
  BrowseQuery _query = const BrowseQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = BrowseQuery(sort: _query.sort));
  }

  Future<void> _filters(List<String> publishers) async {
    final next = await context.sheet<BrowseQuery>(
      (_) => _FilterSheet(query: _query, publishers: publishers),
    );
    if (next != null && mounted) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Browse')),
    body: LibraryView(
      builder: (context, library) {
        final now = DateTime.now();
        final shown = _query.apply(library, now);
        final genres = {for (final s in library.series) s.genre}.toList()
          ..sort();
        final publishers = {
          for (final s in library.series) s.publisher,
        }.toList()..sort();
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SearchField(
                          controller: _search,
                          hint: 'Series, writer or artist',
                          onChanged: (v) =>
                              setState(() => _query = _query.copyWith(text: v)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge.count(
                        count: _query.filterCount,
                        isLabelVisible: _query.filterCount > 0,
                        child: IconButton.outlined(
                          tooltip: 'Sort and filter',
                          onPressed: () => _filters(publishers),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ChoiceChips<String?>(
                    values: [null, ...genres],
                    selected: _query.genre,
                    labelOf: (genre) => genre ?? 'All',
                    onSelected: (genre) => setState(
                      () => _query = _query.copyWith(genre: () => genre),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${shown.length} series, sorted by '
                    '${_query.sort.label.toLowerCase()}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No series match',
                  message: 'Try another spelling or loosen the filters.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisExtent: 276,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 16,
                ),
                itemCount: shown.length,
                itemBuilder: (_, i) =>
                    SeriesCell(series: shown[i], library: library),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class SeriesCell extends StatelessWidget {
  const SeriesCell({super.key, required this.series, required this.library});

  final Series series;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final total = series.issuesOut(now);
    final next = library.nextUnread(series, now);
    final started = library.isRead(IssueRef(series.id, 1));
    return InkWell(
      onTap: () => context.push<void>(SeriesPage(id: series.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ComicCover(series: series),
                if (series.onPullList)
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: context.colors.primary,
                      child: Icon(
                        Icons.bookmark_rounded,
                        size: 16,
                        color: context.colors.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            series.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            next == null
                ? 'All $total read'
                : started
                ? 'Next up #$next of $total'
                : '${series.genre}, $total issues',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.query, required this.publishers});

  final BrowseQuery query;
  final List<String> publishers;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late BrowseQuery _query = widget.query;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Sort and filter', style: context.text.titleLarge),
      const SizedBox(height: 18),
      Text('Sort by', style: context.text.titleSmall),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final sort in SeriesSort.values)
            ChoiceChip(
              label: Text(sort.label),
              selected: _query.sort == sort,
              labelStyle: TextStyle(
                color: _query.sort == sort ? context.colors.onPrimary : null,
              ),
              onSelected: (_) =>
                  setState(() => _query = _query.copyWith(sort: sort)),
            ),
        ],
      ),
      const SizedBox(height: 18),
      Text('Publisher', style: context.text.titleSmall),
      const SizedBox(height: 8),
      ChoiceChips<String?>(
        values: [null, ...widget.publishers],
        selected: _query.publisher,
        labelOf: (p) => p ?? 'Any',
        onSelected: (p) =>
            setState(() => _query = _query.copyWith(publisher: () => p)),
      ),
      const SizedBox(height: 8),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Only series with unread issues'),
        value: _query.onlyUnread,
        onChanged: (v) =>
            setState(() => _query = _query.copyWith(onlyUnread: v)),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(_query),
          child: const Text('Show results'),
        ),
      ),
    ],
  );
}
