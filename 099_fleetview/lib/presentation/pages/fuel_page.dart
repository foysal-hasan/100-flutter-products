import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../fleet_scope.dart';
import 'fuel_form_page.dart';

/// Fuel history of the fleet or one vehicle, with unusual fills marked.
class FuelPage extends StatelessWidget {
  const FuelPage({super.key, this.vehicleId});

  final String? vehicleId;

  void _delete(BuildContext context, FuelLog log) {
    final cubit = context.read<CollectionCubit<FuelLog>>()..remove(log.id);
    context
      ..audit(
        'deleted a fill of ${log.litres.toStringAsFixed(1)} L',
        vehicleId: log.vehicleId,
      )
      ..undoable('Fill deleted', () => cubit.add(log));
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final id = vehicleId;
    final logs =
        fleet.fuel.where((l) => id == null || l.vehicleId == id).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final byVehicle = {
      for (final v in fleet.vehicles)
        if (id == null || v.id == id) v.id: consumption(fleet.fuelOf(v.id)),
    };
    final unusual = {
      for (final list in byVehicle.values)
        for (final c in unusualFills(list)) c.log.id: c.per100km,
    };
    final rates = {
      for (final list in byVehicle.values)
        for (final c in list) c.log.id: c.per100km,
    };
    final litres = logs.fold<double>(0, (sum, l) => sum + l.litres);
    final cents = logs.fold(0, (sum, l) => sum + l.cents);
    final trend = id == null
        ? const <Consumption>[]
        : byVehicle[id] ?? const [];
    final canEdit = fleet.can(Permission.dispatch);
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? 'Fuel' : 'Fuel, ${fleet.vehicleName(id)}'),
      ),
      floatingActionButton: canEdit && fleet.vehicles.isNotEmpty
          ? FloatingActionButton.extended(
              heroTag: 'add_fuel',
              onPressed: () => context.push<void>(FuelFormPage(vehicleId: id)),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Fill'),
            )
          : null,
      body: logs.isEmpty
          ? const EmptyState(
              icon: Icons.local_gas_station_outlined,
              title: 'No fills yet',
              message: 'Record two full tanks to see the consumption.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: StatTile(label: 'Spent', value: money(cents)),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Litres',
                        value: Fmt.number(litres),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Per litre',
                        value: Fmt.money(cents / 100 / litres),
                      ),
                    ),
                  ],
                ),
                if (trend.length > 1) ...[
                  const SectionHeader('Litres per 100 km'),
                  AppCard(
                    child: LineChart(
                      height: 130,
                      values: [for (final c in trend) c.per100km],
                      labels: [
                        Fmt.dayMonth(trend.first.log.date),
                        'average ${averageConsumption(trend)!.toStringAsFixed(1)}',
                        Fmt.dayMonth(trend.last.log.date),
                      ],
                    ),
                  ),
                ],
                const SectionHeader('Fills'),
                for (final l in logs.take(60))
                  ListTile(
                    key: ValueKey(l.id),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      unusual.containsKey(l.id)
                          ? Icons.warning_amber_rounded
                          : Icons.local_gas_station_outlined,
                      color: unusual.containsKey(l.id)
                          ? context.colors.error
                          : null,
                    ),
                    title: Text(
                      '${l.litres.toStringAsFixed(1)} L · ${money(l.cents)}',
                    ),
                    subtitle: Text(
                      [
                        Fmt.dayMonth(l.date),
                        if (id == null) fleet.vehicleName(l.vehicleId),
                        if (rates[l.id] != null)
                          '${rates[l.id]!.toStringAsFixed(1)} L/100 km',
                        if (unusual.containsKey(l.id)) 'unusually high',
                      ].join(' · '),
                    ),
                    trailing: canEdit
                        ? IconButton(
                            tooltip: 'Delete fill',
                            onPressed: () => _delete(context, l),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                            ),
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}
