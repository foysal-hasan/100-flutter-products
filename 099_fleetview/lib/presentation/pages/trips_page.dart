import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/geo.dart';
import '../../domain/trip.dart';
import '../fleet_scope.dart';
import 'trip_form_page.dart';
import '../widgets/activity_cards.dart';

enum _Filter {
  open('Open'),
  late('Late'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const _Filter(this.label);

  final String label;

  bool matches(Trip t, DateTime now) => switch (this) {
    open => t.isOpen,
    late => t.isLate(now),
    delivered => t.status == TripStatus.delivered,
    cancelled => t.status == TripStatus.cancelled,
  };
}

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.open;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final now = DateTime.now();
    final query = _search.text.trim().toLowerCase();
    final trips =
        fleet.trips
            .where(
              (t) =>
                  _filter.matches(t, now) &&
                  '${t.id} ${t.cargo} ${place(t.fromId).name} '
                          '${place(t.toId).name} '
                          '${fleet.vehicleName(t.vehicleId)} '
                          '${fleet.driverName(t.driverId)}'
                      .toLowerCase()
                      .contains(query),
            )
            .toList()
          ..sort(
            (a, b) => _filter == _Filter.open || _filter == _Filter.late
                ? a.departAt.compareTo(b.departAt)
                : b.departAt.compareTo(a.departAt),
          );
    return Scaffold(
      appBar: AppBar(title: const Text('Trips')),
      floatingActionButton: fleet.can(Permission.dispatch)
          ? FloatingActionButton.extended(
              heroTag: 'new_trip',
              onPressed: () => context.push<void>(const TripFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Trip'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchField(
              controller: _search,
              hint: 'Place, cargo, vehicle or driver',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<_Filter>(
            values: _Filter.values,
            selected: _filter,
            labelOf: (f) =>
                '${f.label} ${fleet.trips.where((t) => f.matches(t, now)).length}',
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onSelected: (f) => setState(() => _filter = f),
          ),
          Expanded(
            child: CollectionView<Trip>(
              builder: (context, _) => trips.isEmpty
                  ? EmptyState(
                      icon: Icons.route_outlined,
                      title: query.isEmpty ? 'Nothing here' : 'No trip found',
                      message: _filter == _Filter.late
                          ? 'Every trip is on schedule.'
                          : null,
                      actionLabel: query.isEmpty ? null : 'Clear search',
                      onAction: () => setState(_search.clear),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                      itemCount: trips.length,
                      itemBuilder: (_, i) => TripCard(trips[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
