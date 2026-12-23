import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/reservation.dart';
import '../../domain/ride.dart';
import '../widgets/trip_rows.dart';
import 'reservation_form_page.dart';

enum _Filter {
  all('All'),
  business('Business'),
  personal('Personal'),
  unrated('Not rated'),
  cancelled('Cancelled');

  const _Filter(this.label);

  final String label;

  bool accepts(Ride r) => switch (this) {
    all => true,
    business => r.business,
    personal => !r.business,
    unrated => r.needsRating,
    cancelled => !r.isCompleted,
  };
}

enum _Sort {
  newest('Newest first'),
  price('Highest fare'),
  distance('Longest trip');

  const _Sort(this.label);

  final String label;

  int compare(Ride a, Ride b) => switch (this) {
    newest => b.date.compareTo(a.date),
    price => b.total.compareTo(a.total),
    distance => b.km.compareTo(a.km),
  };
}

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  final _search = TextEditingController();
  bool _upcoming = false;
  _Filter _filter = _Filter.all;
  _Sort _sort = _Sort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = _Filter.all;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Your trips'),
      actions: [
        if (!_upcoming)
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => [
              for (final s in _Sort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
      ],
    ),
    floatingActionButton: _upcoming
        ? FloatingActionButton.extended(
            heroTag: 'reserve',
            backgroundColor: context.colors.primary,
            foregroundColor: context.colors.onPrimary,
            onPressed: () => context.push<void>(const ReservationFormPage()),
            icon: const Icon(Icons.event_rounded),
            label: const Text('Reserve'),
          )
        : null,
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Past')),
                ButtonSegment(value: true, label: Text('Upcoming')),
              ],
              selected: {_upcoming},
              onSelectionChanged: (v) => setState(() => _upcoming = v.first),
            ),
          ),
        ),
        if (!_upcoming) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: SearchField(
              controller: _search,
              hint: 'Search by place or driver',
              onChanged: (_) => setState(() {}),
            ),
          ),
          ChoiceChips<_Filter>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: _Filter.values,
            selected: _filter,
            labelOf: (f) => f.label,
            onSelected: (v) => setState(() => _filter = v),
          ),
        ],
        Expanded(child: _upcoming ? const _UpcomingList() : _past(context)),
      ],
    ),
  );

  Widget _past(BuildContext context) => CollectionView<Ride>(
    empty: const EmptyState(
      icon: Icons.route_outlined,
      title: 'No trips yet',
      message: 'Receipts appear here after your first ride.',
    ),
    builder: (context, rides) {
      final q = _search.text.trim().toLowerCase();
      final drivers = {
        for (final d in context.watch<CollectionCubit<Driver>>().items)
          d.id: d.name,
      };
      final shown =
          rides
              .where(
                (r) =>
                    _filter.accepts(r) &&
                    '${r.destination.name} ${r.pickup.name} '
                            '${drivers[r.driverId] ?? ''}'
                        .toLowerCase()
                        .contains(q),
              )
              .toList()
            ..sort(_sort.compare);
      if (shown.isEmpty) {
        return EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No matching trips',
          actionLabel: 'Clear filters',
          onAction: _clear,
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: shown.length,
        itemBuilder: (context, i) {
          final ride = shown[i];
          final month = Fmt.pattern('MMMM y', ride.date);
          final isFirst =
              _sort == _Sort.newest &&
              (i == 0 || Fmt.pattern('MMMM y', shown[i - 1].date) != month);
          return Column(
            children: [
              if (isFirst)
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(month, style: context.text.titleSmall),
                      ),
                      Text(
                        cents(monthlySpend(shown, ride.date)),
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              RideRow(ride: ride),
              const Divider(),
            ],
          );
        },
      );
    },
  );
}

class _UpcomingList extends StatelessWidget {
  const _UpcomingList();

  @override
  Widget build(BuildContext context) => CollectionView<Reservation>(
    builder: (context, items) {
      final now = DateTime.now();
      final upcoming = items.where((r) => r.at.isAfter(now)).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      if (upcoming.isEmpty) {
        return const EmptyState(
          icon: Icons.event_available_outlined,
          title: 'Nothing reserved',
          message: 'Reserve a ride up to 30 days ahead.',
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        itemCount: upcoming.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) => ReservationCard(item: upcoming[i]),
      );
    },
  );
}
