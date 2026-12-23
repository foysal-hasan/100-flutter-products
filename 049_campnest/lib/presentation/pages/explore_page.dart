import 'package:campnest/core/core.dart';

import '../../domain/search.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../camp_desk.dart';
import '../widgets/region_map.dart';
import '../widgets/site_card.dart';
import '../widgets/site_filters.dart';
import '../widgets/stay_calendar.dart';
import 'camp_settings_page.dart';
import 'inbox_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  SiteQuery _query = const SiteQuery();
  bool _map = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _filter() async {
    final next = await context.sheet<SiteQuery>(
      (_) => SiteFilters(query: _query),
    );
    if (next != null && mounted) setState(() => _query = next);
  }

  Future<void> _pickDates() async {
    final dates = await context.sheet<StayDates>(
      (_) => _DateSheet(initial: _query.dates),
    );
    if (dates == null || !mounted) return;
    setState(
      () => _query = _query.copyWith(
        dates: () => dates.nights == 0 ? null : dates,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = unreadCount(context);
    final dates = _query.dates;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pitch up somewhere'),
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
            onPressed: () => context.push<void>(const CampSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SearchField(
              controller: _search,
              hint: 'Campsite or region',
              onChanged: (v) =>
                  setState(() => _query = _query.copyWith(text: v)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: ActionChip(
                    avatar: const Icon(Icons.calendar_today_rounded, size: 17),
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(
                        dates == null
                            ? 'Any dates'
                            : '${Fmt.dayMonth(dates.start)} to '
                                  '${Fmt.dayMonth(dates.end)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    onPressed: _pickDates,
                  ),
                ),
                Badge.count(
                  count: _query.activeFilters,
                  isLabelVisible: _query.activeFilters > 0,
                  child: ActionChip(
                    avatar: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text('Filters'),
                    onPressed: _filter,
                  ),
                ),
                IconButton(
                  tooltip: _map ? 'Show list' : 'Show map',
                  onPressed: () => setState(() => _map = !_map),
                  icon: Icon(
                    _map ? Icons.view_agenda_outlined : Icons.map_outlined,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: CollectionView<Campsite>(
              builder: (context, all) {
                final reviews = context
                    .watch<CollectionCubit<SiteReview>>()
                    .items;
                final sites = _query.apply(
                  all,
                  occupied: context.watchOccupied(),
                  rating: (id) =>
                      averageStars(reviews.where((r) => r.siteId == id)),
                );
                if (_map) return RegionMap(sites: sites, dates: dates);
                if (sites.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No campsites match',
                    message: 'Try other dates or fewer filters.',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() {
                      _search.clear();
                      _query = const SiteQuery();
                    }),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                  itemCount: sites.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (_, i) => SiteCard(sites[i], dates: dates),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Returns the chosen dates, or zero nights to clear them.
class _DateSheet extends StatefulWidget {
  const _DateSheet({this.initial});

  final StayDates? initial;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late StayDates? _dates = widget.initial;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('When?', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      StayCalendar(dates: _dates, onChanged: (v) => setState(() => _dates = v)),
      const SizedBox(height: Gap.md),
      FilledButton(
        onPressed: _dates == null ? null : () => context.pop(_dates),
        child: Text(
          _dates == null
              ? 'Choose dates'
              : 'Search ${_dates!.nights} night'
                    '${_dates!.nights == 1 ? '' : 's'}',
        ),
      ),
      if (widget.initial != null)
        TextButton(
          onPressed: () => context.pop(StayDates(DateTime.now(), 0)),
          child: const Text('Any dates'),
        ),
    ],
  );
}
