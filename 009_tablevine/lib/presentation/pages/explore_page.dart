import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/venue.dart';
import '../../domain/venue_filter.dart';
import '../formatting.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/inbox_button.dart';
import '../widgets/search_bar.dart';
import '../widgets/venue_card.dart';
import 'booking_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const _anywhere = 'Anywhere';

  final _query = TextEditingController();
  VenueFilter _filter = const VenueFilter();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters(List<Venue> venues) async {
    final next = await context.sheet<VenueFilter>(
      (_) => FilterSheet(
        filter: _filter,
        cuisines: {for (final v in venues) v.cuisine}.toList()..sort(),
      ),
    );
    if (next != null) setState(() => _filter = next);
  }

  void _clear() {
    _query.clear();
    setState(() => _filter = const VenueFilter());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('TableVine'),
      actions: const [
        InboxButton(),
        SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Venue>(
      builder: (context, venues) {
        final visible = _filter.apply(venues);
        final count = _filter.activeCount;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          children: [
            Text(
              'A table worth\ndressing for.',
              style: context.text.displaySmall?.copyWith(height: 1.12),
            ),
            const SizedBox(height: Gap.lg),
            const TableSearchBar(),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: SearchField(
                    controller: _query,
                    hint: 'Name, cuisine or dish',
                    onChanged: (v) =>
                        setState(() => _filter = _filter.copyWith(query: v)),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Filters',
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: () => _openFilters(venues),
                  icon: Badge.count(
                    count: count,
                    isLabelVisible: count > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String>(
              values: [
                _anywhere,
                ...{for (final v in venues) v.area},
              ],
              selected: _filter.area ?? _anywhere,
              onSelected: (v) => setState(
                () => _filter = _filter.copyWith(
                  area: () => v == _anywhere ? null : v,
                ),
              ),
            ),
            const _NextTable(),
            const SizedBox(height: Gap.xl),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.no_meals_outlined,
                title: 'No restaurant fits',
                message: 'Loosen a filter or look in another part of town.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final v in visible) VenueCard(v),
          ],
        );
      },
    ),
  );
}

/// Reminder of the closest booking within a week.
class _NextTable extends StatelessWidget {
  const _NextTable();

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final next =
        (context
                .watch<CollectionCubit<Booking>>()
                .items
                .where((b) => b.isUpcoming(now))
                .toList()
              ..sort((a, b) => a.at.compareTo(b.at)))
            .firstOrNull;
    if (next == null || next.at.difference(now).inDays > 7) {
      return const SizedBox.shrink();
    }
    final ink = context.colors.onPrimary;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg),
      child: AppCard(
        color: context.colors.primary,
        onTap: () => context.push<void>(BookingPage(id: next.id)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    next.venueName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge?.copyWith(color: ink),
                  ),
                  Text(
                    '${dateTimeLabel(next.at)}, table for ${next.party}',
                    style: context.text.bodyMedium?.copyWith(color: ink),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: ink),
          ],
        ),
      ),
    );
  }
}
