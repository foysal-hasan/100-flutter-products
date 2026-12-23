import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/search.dart';
import '../cubits/preferences_cubit.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import '../widgets/listing_card.dart';
import 'filter_sheet.dart';
import 'listing_page.dart';
import 'notices_page.dart';
import 'search_page.dart';
import 'settings_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late StayFilter _filter = _initial;

  StayFilter get _initial => StayFilter(
    freeCancellation: context.read<PreferencesCubit>().state.onlyRefundable,
  );

  Future<void> _search() async {
    final next = await context.push<StayFilter>(SearchPage(filter: _filter));
    if (next != null && mounted) setState(() => _filter = next);
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<StayFilter>(
      (_) => FilterSheet(initial: _filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  bool get _isBrowsing =>
      _filter.query.isEmpty &&
      _filter.dates == null &&
      _filter.guests == 1 &&
      _filter.activeCount == (_filter.freeCancellation ? 1 : 0);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          const _Greeting(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: _SearchPill(filter: _filter, onTap: _search),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Filters',
                  onPressed: _openFilters,
                  icon: Badge.count(
                    count: _filter.activeCount,
                    isLabelVisible: _filter.activeCount > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ChoiceChips<String>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: const ['All', 'Cabin', 'Villa', 'Loft', 'Studio'],
              selected: _filter.type,
              onSelected: (v) =>
                  setState(() => _filter = _filter.copyWith(type: v)),
            ),
          ),
          Expanded(
            child: CollectionView<Listing>(
              builder: (context, items) {
                final shown = searchStays(
                  items,
                  _filter,
                  bookings: context.watch<BookingCubit>().items,
                  reviews: context.watch<ReviewCubit>().items,
                );
                if (shown.isEmpty) {
                  return EmptyState(
                    icon: Icons.house_outlined,
                    title: 'No homes match',
                    message: 'Try other dates, fewer filters or a wider area.',
                    actionLabel: 'Clear everything',
                    onAction: () => setState(() => _filter = _initial),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  children: [
                    if (_isBrowsing) const _RecentStrip(),
                    if (!_isBrowsing)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          plural(shown.length, 'home'),
                          style: context.text.titleMedium,
                        ),
                      ),
                    for (final home in shown)
                      ListingCard(home, dates: _filter.dates),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name ?? 'Me');
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context
        .watchNotices()
        .where((n) => !read.contains(n.id))
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Find your next key',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.headlineSmall,
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push<void>(const NoticesPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Account and settings',
            onPressed: () => context.push<void>(const StaySettingsPage()),
            icon: Avatar(name, size: 32),
          ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.filter, required this.onTap});

  final StayFilter filter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    elevation: 3,
    shadowColor: Colors.black26,
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: context.colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filter.query.isEmpty ? 'Anywhere' : filter.query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${filter.dates == null ? 'Any week' : spanLabel(filter.dates!)}, '
                    '${filter.guests == 1 ? 'add guests' : plural(filter.guests, 'guest')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RecentStrip extends StatelessWidget {
  const _RecentStrip();

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<PreferencesCubit>().state.recent;
    final cubit = context.watch<ListingCubit>();
    final homes = [for (final id in ids) ?cubit.byId(id)];
    if (homes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Recently viewed',
          padding: const EdgeInsets.only(bottom: 10),
          actionLabel: 'Clear',
          onAction: context.read<PreferencesCubit>().clearRecent,
        ),
        SizedBox(
          height: 124,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: homes.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => SizedBox(
              width: 136,
              child: InkWell(
                onTap: () =>
                    context.push<void>(ListingPage(listingId: homes[i].id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: HomeArt(homes[i], radius: 14)),
                    const SizedBox(height: 6),
                    Text(
                      homes[i].city,
                      maxLines: 1,
                      style: context.text.labelLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}
