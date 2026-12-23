import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../../domain/geo.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import '../widgets/fleet_widgets.dart';
import '../widgets/tone.dart';
import '../widgets/vehicle_sections.dart';
import 'fuel_form_page.dart';
import 'fuel_page.dart';
import 'inspection_page.dart';
import 'order_form_page.dart';
import 'trip_form_page.dart';
import 'vehicle_form_page.dart';
import '../widgets/activity_cards.dart';

class VehiclePage extends StatelessWidget {
  const VehiclePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final v = fleet.vehicle(id);
    if (v == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.no_crash_outlined,
          title: 'Vehicle not found',
          message: 'It may have been retired.',
        ),
      );
    }
    final state = fleet.stateOf(v);
    final trip = activeTrip(id, fleet.trips);
    final rate = averageConsumption(consumption(fleet.fuelOf(id)));
    final report = CostReport(
      fuel: fleet.fuel,
      orders: fleet.orders,
      trips: fleet.trips,
      now: DateTime.now(),
    );
    final perKm = report.centsPerKm(id);
    final trips = fleet.trips.where((t) => t.vehicleId == id).toList()
      ..sort((a, b) => b.departAt.compareTo(a.departAt));
    final orders = fleet.orders.where((o) => o.vehicleId == id).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(v.name),
        actions: [
          if (fleet.can(Permission.manageFleet))
            IconButton(
              tooltip: 'Edit vehicle',
              onPressed: () => context.push<void>(VehicleFormPage(vehicle: v)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              spacing: Gap.lg,
              children: [
                Row(
                  spacing: Gap.lg,
                  children: [
                    VehicleIcon(v, size: 72),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Plate(v.plate),
                          Text(
                            '${v.kind.label}, ${Fmt.number(v.payloadKg)} kg',
                          ),
                          Pill(
                            trip == null
                                ? '${state.label} · ${place(v.placeId).name}'
                                : 'Moving to ${place(trip.toId).name}',
                            color: context.tone(state.color),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final (value, label) in [
                      (fleet.distance(v.odometer), 'odometer'),
                      (
                        rate == null ? '-' : '${rate.toStringAsFixed(1)} L',
                        'per 100 km',
                      ),
                      (perKm == null ? '-' : money(perKm.round()), 'per km'),
                    ])
                      Expanded(
                        child: Column(
                          children: [
                            FittedBox(
                              child: Text(
                                value,
                                style: context.text.titleLarge,
                              ),
                            ),
                            Text(
                              label,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          _Actions(v, fleet),
          const SectionHeader('Driver'),
          DriverPicker(v),
          const SectionHeader('Condition'),
          ConditionCard(v),
          const SectionHeader('Papers'),
          PapersCard(v),
          SectionHeader(
            'Fuel',
            actionLabel: 'History',
            onAction: () => context.push<void>(FuelPage(vehicleId: id)),
          ),
          AppCard(
            child: Row(
              spacing: Gap.lg,
              children: [
                ProgressRing(
                  value: v.fuel,
                  size: 72,
                  thickness: 8,
                  color: v.fuel < 0.15 ? context.colors.error : null,
                  child: Text(
                    Fmt.percent(v.fuel),
                    style: context.text.titleSmall,
                  ),
                ),
                Expanded(
                  child: Text(
                    '${(v.tank * v.fuel).round()} of ${v.tank} litres\n'
                    '${rate == null ? 'No consumption data yet' : 'about ${fleet.distance(v.tank * v.fuel / rate * 100)} left'}',
                    style: context.text.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
          if (orders.isNotEmpty) ...[
            const SectionHeader('Workshop'),
            for (final o in orders.take(3)) OrderCard(o),
          ],
          const SectionHeader('Trips'),
          if (trips.isEmpty) const Text('No trips yet.'),
          for (final t in trips.take(4)) TripCard(t),
          VehicleAudit(id),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.vehicle, this.fleet);

  final Vehicle vehicle;
  final Fleet fleet;

  @override
  Widget build(BuildContext context) {
    final actions = [
      if (fleet.can(Permission.dispatch))
        ('Trip', Icons.route_outlined, TripFormPage(vehicleId: vehicle.id)),
      if (fleet.can(Permission.repair))
        ('Check', Icons.checklist_rounded, InspectionPage(vehicle: vehicle)),
      if (fleet.can(Permission.repair))
        ('Repair', Icons.build_outlined, OrderFormPage(vehicleId: vehicle.id)),
      if (fleet.can(Permission.dispatch))
        (
          'Fuel',
          Icons.local_gas_station_outlined,
          FuelFormPage(vehicleId: vehicle.id),
        ),
    ];
    return Row(
      spacing: Gap.sm,
      children: [
        for (final (label, icon, page) in actions)
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 14),
              onTap: () => context.push<void>(page),
              child: Column(
                spacing: 6,
                children: [
                  Icon(icon, color: context.colors.primary),
                  Text(label, style: context.text.labelLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
