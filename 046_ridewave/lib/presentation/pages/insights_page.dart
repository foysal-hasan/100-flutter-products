import 'package:ridewave/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../actions/ride_actions.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';

const _typeColors = {
  RideType.moto: Color(0xFFF59E0B),
  RideType.wave: Color(0xFF22C55E),
  RideType.comfort: Color(0xFF3B82F6),
  RideType.van: Color(0xFF8B5CF6),
};

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ride insights')),
    body: CollectionView<Ride>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to show yet',
        message: 'Take a ride and your spending appears here.',
      ),
      builder: (context, rides) {
        final data = RideInsights(rides, DateTime.now());
        final settings = context.watch<SettingsCubit>().state;
        final months = data.monthly(6);
        final previous = months[4].$2;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text(cents(data.spent), style: context.text.displayMedium),
            Text(
              'this month, on pace for ${cents(data.projected)}. '
              'Last month was ${cents(previous)}.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xl),
            AppCard(
              child: BarChart(
                height: 180,
                highlight: 5,
                color: context.colors.tertiary,
                format: (v) => Fmt.money(v, decimals: 0),
                points: [
                  for (final (month, total) in months)
                    ChartPoint(Fmt.pattern('MMM', month), total / 100),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(label: 'Trips', value: '${data.trips}'),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Travelled',
                    value: settings.distance(data.km),
                  ),
                ),
                Expanded(
                  child: StatTile(label: 'Saved', value: cents(data.saved)),
                ),
              ],
            ),
            if (data.byType.isNotEmpty) ...[
              const SectionHeader('By ride type'),
              AppCard(child: _TypeBreakdown(totals: data.byType)),
            ],
            const SectionHeader('Where you go most'),
            for (final (ride, count) in data.topDestinations(5))
              RowTile(
                leading: const IconBadge(Icons.place_outlined),
                title: ride.destination.name,
                subtitle: '$count trip${count == 1 ? '' : 's'}',
                trailing: const Icon(Icons.north_east_rounded, size: 18),
                onTap: () => context.planTrip(
                  pickup: ride.pickup,
                  destination: ride.destination,
                  type: settings.defaultType,
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _TypeBreakdown extends StatelessWidget {
  const _TypeBreakdown({required this.totals});

  final Map<RideType, int> totals;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      DonutChart(
        size: 116,
        thickness: 18,
        points: [
          for (final MapEntry(:key, :value) in totals.entries)
            ChartPoint(key.label, value.toDouble(), color: _typeColors[key]),
        ],
      ),
      const SizedBox(width: 20),
      Expanded(
        child: Column(
          children: [
            for (final MapEntry(:key, :value) in totals.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(Icons.circle, size: 10, color: _typeColors[key]),
                    Expanded(child: Text(key.label)),
                    Text(cents(value), style: context.text.titleSmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
