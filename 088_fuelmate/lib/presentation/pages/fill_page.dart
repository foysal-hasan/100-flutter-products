import 'package:fuelmate/core/core.dart';

import '../../domain/fuel.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import 'fill_form_page.dart';
import 'station_page.dart';

class FillPage extends StatelessWidget {
  const FillPage({super.key, required this.fillId});

  final String fillId;

  @override
  Widget build(BuildContext context) {
    final fill = context.select(
      (CollectionCubit<FillUp> c) =>
          c.state.items.where((f) => f.id == fillId).firstOrNull,
    );
    final vehicle = context.select(
      (CollectionCubit<Vehicle> c) =>
          c.state.items.where((v) => v.id == fill?.vehicleId).firstOrNull,
    );
    if (fill == null || vehicle == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.local_gas_station_outlined,
          title: 'This entry was deleted',
        ),
      );
    }
    final prefs = context.prefs;
    final units = prefs.units;
    final fuel = vehicle.fuel;
    final view = context.watchView(vehicle);
    final segment = view.segments.where((s) => s.to.id == fill.id).firstOrNull;
    final average = view.average;
    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.name),
        actions: [
          IconButton(
            tooltip: 'Edit entry',
            onPressed: () =>
                context.push<void>(FillFormPage(vehicle: vehicle, fill: fill)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete entry',
            onPressed: () => context
              ..removeWithUndo<FillUp>(fill, 'Entry deleted')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Text(prefs.money(fill.totalCents), style: context.text.displayMedium),
          Text(
            '${units.volume(fill.amount, fuel)} on ${Fmt.date(fill.date)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          if (segment != null && average != null)
            _SegmentCard(segment: segment, average: average, fuel: fuel)
          else
            AppCard(
              child: Text(
                fill.isFull
                    ? 'Consumption appears after the next full tank.'
                    : 'A partial fill is counted with the next full tank.',
              ),
            ),
          const SizedBox(height: 12),
          FactCard(
            children: [
              FactRow(
                'Price per ${units.volumeUnit(fuel)}',
                Fmt.money(
                  units.unitPriceFromLitres(fill.unitPrice, fuel),
                  symbol: prefs.symbol,
                  decimals: 3,
                ),
              ),
              FactRow('Odometer', units.distance(fill.odometer)),
              FactRow('Tank', fill.isFull ? 'Filled to full' : 'Partial'),
              if (fill.missedPrevious)
                const FactRow('Before this', 'An entry was missed'),
              if (fill.notes.isNotEmpty) FactRow('Notes', fill.notes),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push<void>(
              StationPage(vehicle: vehicle, station: fill.station),
            ),
            child: Row(
              children: [
                const Icon(Icons.place_outlined),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(fill.station, style: context.text.titleMedium),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({
    required this.segment,
    required this.average,
    required this.fuel,
  });

  final FuelSegment segment;
  final double average;
  final FuelType fuel;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final units = prefs.units;
    final difference = segment.per100 / average - 1;
    final isBetter = difference <= 0;
    final tone = isBetter
        ? readable(context, goodColor)
        : readable(context, warnColor);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Since the last full tank',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(
            units.consumption(segment.per100, fuel),
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                isBetter
                    ? Icons.trending_down_rounded
                    : Icons.trending_up_rounded,
                size: 18,
                color: tone,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  difference.abs() < 0.005
                      ? 'Right on your average'
                      : '${Fmt.percent(difference.abs())} '
                            '${isBetter ? 'less' : 'more'} fuel than usual',
                  style: context.text.titleSmall?.copyWith(color: tone),
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          Text(
            '${units.distance(segment.km)} on '
            '${units.volume(segment.amount, fuel)}, '
            '${prefs.money(units.distanceToKm(100) * segment.cents / segment.km)}'
            ' per 100 ${units.distanceUnit}',
            style: context.text.bodyMedium,
          ),
        ],
      ),
    );
  }
}
