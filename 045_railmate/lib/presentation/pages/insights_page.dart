import 'package:railmate/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/network.dart';
import '../rail_context.dart';
import '../widgets/rail_bits.dart';
import 'station_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final insights = TravelInsights(
      tickets: context.watch<TicketCubit>().items,
      trains: context.watch<TrainCubit>().items,
      stations: context.watch<StationCubit>().items,
      now: now,
    );
    if (insights.trips == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Travel insights')),
        body: const EmptyState(
          icon: Icons.insights_rounded,
          title: 'No trips yet',
          message: 'Distance, spending and saved emissions show up here.',
        ),
      );
    }
    final months = insights.lastMonths(6, now);
    final most = insights.topStations.first.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Travel insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF14532D),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.eco_rounded, size: 46, color: Colors.white),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${insights.co2Saved.toStringAsFixed(0)} kg CO2 saved',
                        style: context.text.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'compared with driving the same distance',
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              for (final (label, value) in [
                ('Trips', '${insights.trips}'),
                ('Distance', '${Fmt.number(insights.km.round())} km'),
                ('On board', durationOf(insights.minutes)),
              ])
                Expanded(
                  child: StatTile(label: label, value: value),
                ),
            ],
          ),
          const SectionHeader('Spending'),
          AppCard(
            child: BarChart(
              height: 170,
              format: (v) => v == 0 ? '' : Fmt.money(v, decimals: 0),
              points: [
                for (final (month, cents) in months)
                  ChartPoint(Fmt.pattern('MMM', month), cents / 100),
              ],
              highlight: months.length - 1,
            ),
          ),
          const SectionHeader('Punctuality'),
          AppCard(
            child: Row(
              children: [
                ProgressRing(
                  value: insights.punctuality,
                  size: 92,
                  thickness: 11,
                  color: onTimeColor,
                  child: Text(
                    Fmt.percent(insights.punctuality),
                    style: context.text.titleMedium,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    '${insights.onTime} of ${plural(insights.trips, 'trip')} '
                    'arrived within five minutes of plan.'
                    '${insights.refundedCents > 0 ? ' You got ${price(insights.refundedCents)} back for delays.' : ''}',
                    style: context.text.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Where you go'),
          for (final e in insights.topStations.take(5))
            InkWell(
              onTap: () => context.push<void>(StationPage(stationId: e.key)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    SizedBox(
                      width: 118,
                      child: Text(
                        context.stationName(e.key),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: e.value / most,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${e.value}',
                        textAlign: TextAlign.end,
                        style: context.text.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
