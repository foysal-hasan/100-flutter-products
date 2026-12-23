import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/trip.dart';
import '../fleet_scope.dart';
import '../widgets/district_map.dart';
import '../widgets/fleet_widgets.dart';
import '../widgets/tone.dart';
import 'driver_page.dart';
import 'trip_form_page.dart';
import 'vehicle_page.dart';
import '../widgets/trip_parts.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key, required this.id});

  final String id;

  Future<void> _deliver(BuildContext context, Trip trip) async {
    final name = await context.sheet<String>((_) => const SignForm());
    if (name != null && context.mounted) context.deliverTrip(trip, name);
  }

  Future<void> _cancel(BuildContext context, Trip trip) async {
    if (!await context.confirm(
          title: 'Cancel trip ${trip.id}?',
          message: 'The vehicle and driver become free at that time.',
          action: 'Cancel trip',
        ) ||
        !context.mounted) {
      return;
    }
    final cubit = context.read<CollectionCubit<Trip>>();
    await cubit.update(trip.copyWith(status: TripStatus.cancelled));
    if (!context.mounted) return;
    context
      ..audit('cancelled trip ${trip.id}', vehicleId: trip.vehicleId)
      ..undoable('Trip cancelled', () => cubit.update(trip));
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final trip = fleet.trip(id);
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.route_outlined,
          title: 'Trip not found',
        ),
      );
    }
    final now = DateTime.now();
    final vehicle = fleet.vehicle(trip.vehicleId);
    final driver = fleet.driver(trip.driverId);
    final canEdit = fleet.can(Permission.dispatch);
    final late = trip.isLate(now);
    final problems = vehicle == null || driver == null
        ? const <String>['Vehicle or driver is no longer in the fleet.']
        : trip.status == TripStatus.planned
        ? tripProblems(
            trip,
            vehicle: vehicle,
            driver: driver,
            trips: fleet.trips,
            maxDrivingHours: fleet.prefs.maxDrivingHours,
          )
        : const <String>[];
    final busy = activeTrip(trip.vehicleId, fleet.trips);
    return Scaffold(
      appBar: AppBar(
        title: Text('Trip ${trip.id}'),
        actions: [
          if (canEdit && trip.status == TripStatus.planned) ...[
            IconButton(
              tooltip: 'Edit trip',
              onPressed: () => context.push<void>(TripFormPage(trip: trip)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Cancel trip',
              onPressed: () => _cancel(context, trip),
              icon: const Icon(Icons.event_busy_outlined),
            ),
          ],
        ],
      ),
      bottomNavigationBar: !canEdit || !trip.isOpen
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: trip.status == TripStatus.planned
                    ? FilledButton(
                        onPressed: problems.isNotEmpty || busy != null
                            ? null
                            : () => context.startTrip(trip),
                        child: Text(
                          busy == null
                              ? 'Start trip'
                              : 'Vehicle is on trip ${busy.id}',
                        ),
                      )
                    : FilledButton(
                        onPressed: () => _deliver(context, trip),
                        child: const Text('Confirm delivery'),
                      ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(
            height: 300,
            child: DistrictMap(
              vehicles: [
                if (vehicle != null && trip.status == TripStatus.driving)
                  vehicle,
              ],
              selectedId: trip.vehicleId,
              trip: trip,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Pill(
                      late ? 'Late' : trip.status.label,
                      color: context.tone(
                        late ? const Color(0xFFDC2626) : trip.status.color,
                      ),
                    ),
                    const Spacer(),
                    if (trip.status == TripStatus.driving)
                      Text(
                        trip.arriveAt.isAfter(now)
                            ? '${trip.arriveAt.difference(now).inMinutes} min to go'
                            : 'Should have arrived',
                        style: context.text.titleSmall,
                      ),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                TripStops(trip),
                for (final p in problems)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.md),
                    child: TripProblem(p),
                  ),
                const SectionHeader('Load'),
                AppCard(
                  child: Column(
                    children: [
                      InfoRow('Cargo', trip.cargo),
                      InfoRow(
                        'Weight',
                        '${Fmt.number(trip.weightKg)} kg'
                            '${vehicle == null ? '' : ' of ${Fmt.number(vehicle.payloadKg)}'}',
                      ),
                      InfoRow('Distance', fleet.distance(trip.km)),
                      InfoRow(
                        'Driving time',
                        '${trip.driving.inHours} h '
                            '${trip.driving.inMinutes % 60} min',
                      ),
                      if (trip.receivedBy.isNotEmpty)
                        InfoRow('Signed by', trip.receivedBy),
                    ],
                  ),
                ),
                const SectionHeader('Crew'),
                Card(
                  child: Column(
                    children: [
                      if (vehicle != null)
                        VehicleRow(
                          vehicle,
                          onTap: () =>
                              context.push<void>(VehiclePage(id: vehicle.id)),
                        ),
                      const Divider(indent: 16),
                      if (driver != null)
                        ListTile(
                          leading: Avatar(driver.name),
                          title: Text(driver.name),
                          subtitle: Text(driver.phone),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () =>
                              context.push<void>(DriverPage(id: driver.id)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
