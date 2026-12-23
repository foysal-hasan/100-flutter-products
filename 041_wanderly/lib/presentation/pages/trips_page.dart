import 'package:wanderly/core/core.dart';

import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../travel_context.dart';
import '../widgets/trip_cards.dart';
import 'inbox_page.dart';
import 'insights_page.dart';
import 'settings_page.dart';
import 'trip_detail_page.dart';
import 'trip_form_page.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select(
      (AccountCubit c) => c.state.user?.name.split(' ').first ?? 'traveller',
    );
    final read = context.watch<PreferencesCubit>().state.readAlerts;
    final unread = context
        .watchAlerts()
        .where((a) => !read.contains(a.id))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, $name'),
        actions: [
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const TravelSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'newTrip',
        onPressed: () => context.push<void>(const TripFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Plan a trip'),
      ),
      body: CollectionView<Trip>(
        empty: EmptyState(
          icon: Icons.luggage_outlined,
          title: 'No trips yet',
          message: 'Plan one from scratch or pick a place in Explore.',
          actionLabel: 'Browse places',
          onAction: () => AppShell.goTo(context, 1),
        ),
        builder: (context, trips) => _TripList(trips),
      ),
    );
  }
}

class _TripList extends StatelessWidget {
  const _TripList(this.trips);

  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final open = trips.where((t) => !t.isPast(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    final past = trips.where((t) => t.isPast(now)).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    void openTrip(Trip trip) =>
        context.push<void>(TripDetailPage(tripId: trip.id));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      children: [
        if (open.isNotEmpty)
          NextTripCard(trip: open.first, onTap: () => openTrip(open.first)),
        if (open.length > 1) const SectionHeader('On the horizon'),
        for (final trip in open.skip(1))
          TripRow(trip: trip, onTap: () => openTrip(trip)),
        if (past.isNotEmpty) ...[
          SectionHeader(
            'Memories',
            actionLabel: 'Travel insights',
            onAction: () => context.push<void>(const InsightsPage()),
          ),
          for (final trip in past)
            TripRow(trip: trip, onTap: () => openTrip(trip)),
        ],
      ],
    );
  }
}
