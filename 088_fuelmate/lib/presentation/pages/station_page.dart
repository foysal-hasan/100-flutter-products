import 'package:fuelmate/core/core.dart';

import '../../domain/fuel.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import '../widgets/log_entry.dart';

class StationPage extends StatelessWidget {
  const StationPage({super.key, required this.vehicle, required this.station});

  final Vehicle vehicle;
  final String station;

  @override
  Widget build(BuildContext context) {
    final view = context.watchView(vehicle);
    final stats = stationStats(
      view.fills,
    ).where((s) => s.name == station).firstOrNull;
    if (stats == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.place_outlined,
          title: 'No visits left at this station',
        ),
      );
    }
    final prefs = context.prefs;
    final fuel = vehicle.fuel;
    String price(double value) => Fmt.money(
      prefs.units.unitPriceFromLitres(value, fuel),
      symbol: prefs.symbol,
      decimals: 3,
    );
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Text(stats.name, style: context.text.headlineMedium),
          const SizedBox(height: 16),
          FactCard(
            children: [
              FactRow('Latest price', price(stats.latestPrice)),
              FactRow('Average price', price(stats.averagePrice)),
              FactRow('Visits', '${stats.fills.length}'),
              FactRow('Spent here', prefs.money(stats.totalCents)),
            ],
          ),
          if (stats.fills.length > 1) ...[
            SectionHeader('Price per ${prefs.units.volumeUnit(fuel)}'),
            AppCard(
              child: LineChart(
                height: 110,
                color: context.colors.tertiary,
                values: [
                  for (final f in stats.fills)
                    prefs.units.unitPriceFromLitres(f.unitPrice, fuel),
                ],
                labels: [
                  Fmt.dayMonth(stats.fills.first.date),
                  Fmt.dayMonth(stats.fills.last.date),
                ],
              ),
            ),
          ],
          const SectionHeader('Visits'),
          LogCard(
            entries: [for (final f in stats.fills.reversed) LogEntry.fill(f)],
            view: view,
          ),
        ],
      ),
    );
  }
}
