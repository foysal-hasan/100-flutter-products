import 'package:pollster/core/core.dart';

import '../../domain/discover.dart';
import '../../domain/poll.dart';
import '../poll_scope.dart';
import '../widgets/browse_filters.dart';
import '../widgets/poll_row.dart';

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  final _search = TextEditingController();
  PollQuery _query = const PollQuery();
  PollSort _sort = PollSort.trending;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _query = const PollQuery();
  });

  Future<void> _openFilters() async {
    final result = await context.sheet<PollQuery>(
      (_) => BrowseFilters(query: _query),
    );
    if (result != null && mounted) setState(() => _query = result);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Browse'),
      actions: [
        PopupMenuButton<PollSort>(
          tooltip: 'Sort polls',
          initialValue: _sort,
          onSelected: (s) => setState(() => _sort = s),
          icon: const Icon(Icons.swap_vert_rounded),
          itemBuilder: (_) => [
            for (final s in PollSort.values)
              PopupMenuItem(value: s, child: Text(s.label)),
          ],
        ),
        Badge.count(
          count: _query.filterCount,
          isLabelVisible: _query.filterCount > 0,
          offset: const Offset(-4, 4),
          child: IconButton(
            tooltip: 'Filters',
            onPressed: _openFilters,
            icon: const Icon(Icons.tune_rounded),
          ),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Poll>(
      builder: (context, _) {
        final now = DateTime.now();
        final polls = sortPolls(
          context.watchPolls().visiblePolls.where(
            (p) => _query.matches(p, now),
          ),
          _sort,
          now,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Search questions and answers',
              onChanged: (v) =>
                  setState(() => _query = _query.copyWith(text: v.trim())),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<PollCategory?>(
              values: const [null, ...PollCategory.values],
              selected: _query.category,
              labelOf: (c) => c?.label ?? 'All',
              onSelected: (c) =>
                  setState(() => _query = _query.copyWith(category: () => c)),
            ),
            const SizedBox(height: Gap.lg),
            if (polls.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching polls',
                message: 'Nobody has asked this yet, or a filter hides it.',
                actionLabel: 'Clear search and filters',
                onAction: _clear,
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Text(
                  '${polls.length} ${polls.length == 1 ? 'poll' : 'polls'} · ${_sort.label}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            for (final p in polls) PollRow(key: ValueKey(p.id), poll: p),
          ],
        );
      },
    ),
  );
}
