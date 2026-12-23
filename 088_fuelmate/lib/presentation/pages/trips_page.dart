import 'package:flutter/services.dart';
import 'package:fuelmate/core/core.dart';

import '../../domain/trip.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/log_entry.dart';
import 'trip_form_page.dart';

/// Logbook with the business distance and what it is worth.
class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  TripPurpose? _purpose;

  Future<void> _export(List<Trip> trips) async {
    await Clipboard.setData(ClipboardData(text: tripsCsv(trips)));
    if (mounted) context.toast('${trips.length} trips copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final view = context.watchVehicle();
    if (view == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.garage_outlined,
          title: 'Your garage is empty',
        ),
      );
    }
    final trips = [
      for (final trip in view.trips)
        if (_purpose == null || trip.purpose == _purpose) trip,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trips'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: trips.isEmpty ? null : () => _export(trips),
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'New trip',
            onPressed: () =>
                context.push<void>(TripFormPage(vehicleId: view.vehicle.id)),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          _ClaimCard(trips: view.trips),
          const SizedBox(height: 16),
          ChoiceChips<TripPurpose?>(
            values: const [null, ...TripPurpose.values],
            selected: _purpose,
            labelOf: (purpose) => purpose?.label ?? 'All',
            onSelected: (purpose) => setState(() => _purpose = purpose),
          ),
          const SizedBox(height: 14),
          if (trips.isEmpty)
            EmptyState(
              icon: Icons.route_rounded,
              title: 'No trips here',
              message: _purpose == null
                  ? 'Log a trip to build your logbook.'
                  : 'No ${_purpose!.label.toLowerCase()} trips yet.',
              actionLabel: _purpose == null ? null : 'Show all trips',
              onAction: () => setState(() => _purpose = null),
            )
          else
            LogCard(
              entries: [for (final trip in trips) LogEntry.trip(trip)],
              view: view,
            ),
        ],
      ),
    );
  }
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({required this.trips});

  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final km = {
      for (final purpose in TripPurpose.values)
        purpose: trips
            .where((t) => t.purpose == purpose)
            .fold(0, (sum, t) => sum + t.km),
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DefaultTextStyle(
        style: context.text.bodyMedium!.copyWith(
          color: const Color(0xFFA1A1AA),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Business claim'),
            Text(
              prefs.money(claimCents(trips, prefs.claimCentsPerKm)),
              style: context.text.displaySmall?.copyWith(color: Colors.white),
            ),
            Text(
              '${prefs.units.distance(km[TripPurpose.business]!)} at '
              '${prefs.money(prefs.units.distanceToKm(1) * prefs.claimCentsPerKm)}'
              ' per ${prefs.units.distanceUnit}',
            ),
            const SizedBox(height: 14),
            Text(
              'Commute ${prefs.units.distance(km[TripPurpose.commute]!)}, '
              'private ${prefs.units.distance(km[TripPurpose.private]!)}',
            ),
          ],
        ),
      ),
    );
  }
}
