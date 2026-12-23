import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/trail.dart';
import '../cubits/walk_cubit.dart';
import '../widgets/trail_card.dart';
import '../widgets/trail_filters.dart';
import 'inbox_page.dart';
import 'hiker_settings_page.dart';
import 'walk_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  TrailQuery _query = const TrailQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _filter() async {
    final next = await context.sheet<TrailQuery>(
      (_) => TrailFilters(query: _query),
    );
    if (next != null && mounted) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) {
    final unread = unreadCount(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find your trail'),
        actions: [
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const HikerSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Trail or region',
                    onChanged: (v) =>
                        setState(() => _query = _query.copyWith(text: v)),
                  ),
                ),
                Badge.count(
                  count: _query.activeFilters,
                  isLabelVisible: _query.activeFilters > 0,
                  child: IconButton.filled(
                    tooltip: 'Filters',
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _filter,
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          ChoiceChips<Difficulty?>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            values: const [null, ...Difficulty.values],
            selected: _query.difficulty,
            labelOf: (d) => d?.label ?? 'All levels',
            onSelected: (d) =>
                setState(() => _query = _query.copyWith(difficulty: () => d)),
          ),
          const SizedBox(height: 10),
          const _ActiveWalkBanner(),
          Expanded(
            child: CollectionView<Trail>(
              builder: (context, all) {
                final reviews = context.watch<CollectionCubit<Review>>().items;
                final trails = _query.apply(
                  all,
                  month: DateTime.now().month,
                  rating: (id) =>
                      averageStars(reviews.where((r) => r.trailId == id)),
                );
                if (trails.isEmpty) {
                  return EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: 'No trails match',
                    message: 'Try fewer filters or another region.',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() {
                      _search.clear();
                      _query = const TrailQuery();
                    }),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: trails.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (_, i) => TrailCard(trails[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveWalkBanner extends StatelessWidget {
  const _ActiveWalkBanner();

  @override
  Widget build(BuildContext context) => BlocBuilder<WalkCubit, WalkState>(
    builder: (context, walk) => walk.trail == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: AppCard(
              color: context.colors.primary,
              onTap: () => context.push<void>(const WalkPage()),
              child: Row(
                spacing: 12,
                children: [
                  Icon(Icons.hiking_rounded, color: context.colors.onPrimary),
                  Expanded(
                    child: Text(
                      'On ${walk.trail!.name}, ${Fmt.percent(walk.progress)}',
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: context.colors.onPrimary,
                  ),
                ],
              ),
            ),
          ),
  );
}
