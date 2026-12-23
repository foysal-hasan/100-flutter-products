import 'package:fuelmate/core/core.dart';

import '../../domain/fuel.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import 'station_page.dart';

/// Stations ranked by what this vehicle paid there.
class StationsPage extends StatelessWidget {
  const StationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final view = context.watchVehicle();
    final stations = view == null
        ? const <StationStats>[]
        : stationStats(view.fills);
    return Scaffold(
      appBar: AppBar(title: const Text('Price comparison')),
      body: view == null || stations.isEmpty
          ? const EmptyState(
              icon: Icons.price_check_rounded,
              title: 'No prices yet',
              message: 'Log fill-ups to compare stations.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                if (stations.length > 1) ...[
                  _SavingCard(stations: stations, view: view),
                  const SizedBox(height: 16),
                ],
                for (final (i, station) in stations.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _StationCard(
                      station: station,
                      isCheapest: i == 0 && stations.length > 1,
                      vehicle: view.vehicle,
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SavingCard extends StatelessWidget {
  const _SavingCard({required this.stations, required this.view});

  final List<StationStats> stations;
  final VehicleView view;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final gap = stations.last.averagePrice - stations.first.averagePrice;
    final saving = gap * view.vehicle.capacity;
    return AppCard(
      color: readable(context, goodColor).withValues(alpha: 0.10),
      child: Text(
        'A full tank at ${stations.first.name} costs '
        '${Fmt.money(saving, symbol: prefs.symbol)} less than at '
        '${stations.last.name}.',
        style: context.text.titleSmall,
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({
    required this.station,
    required this.isCheapest,
    required this.vehicle,
  });

  final StationStats station;
  final bool isCheapest;
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final fuel = vehicle.fuel;
    return AppCard(
      onTap: () => context.push<void>(
        StationPage(vehicle: vehicle, station: station.name),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(station.name, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${station.fills.length} '
                  '${station.fills.length == 1 ? 'visit' : 'visits'}, '
                  'last ${Fmt.dayMonth(station.fills.last.date)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (isCheapest) ...[
                  const SizedBox(height: 8),
                  Pill('Cheapest', color: readable(context, goodColor)),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(
                  prefs.units.unitPriceFromLitres(station.averagePrice, fuel),
                  symbol: prefs.symbol,
                  decimals: 3,
                ),
                style: context.text.titleLarge,
              ),
              Text(
                'average per ${prefs.units.volumeUnit(fuel)}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
