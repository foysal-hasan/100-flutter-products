import 'package:wanderly/core/core.dart';

import '../../domain/travel_stats.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../travel_context.dart';
import '../widgets/kinds.dart';
import 'trip_detail_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final stats = TravelStats(
      trips: context.watch<TripCubit>().items,
      expenses: context.watch<ExpenseCubit>().items,
      currency: context.watch<PreferencesCubit>().state.currency,
      now: now,
    );
    if (stats.taken.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Travel insights')),
        body: const EmptyState(
          icon: Icons.insights_rounded,
          title: 'No finished trips yet',
          message: 'Your numbers appear after the first journey.',
        ),
      );
    }
    final perMonth = stats.daysPerMonth(_year);
    return Scaffold(
      appBar: AppBar(title: const Text('Travel insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.public_rounded,
                  label: 'Countries',
                  value: '${stats.countries.length}',
                ),
              ),
              Expanded(
                child: StatTile(
                  icon: Icons.nights_stay_outlined,
                  label: 'Days away',
                  value: '${stats.daysAway}',
                ),
              ),
              Expanded(
                child: StatTile(
                  icon: Icons.payments_outlined,
                  label: 'Per day',
                  value: money(stats.perDay, stats.currency),
                ),
              ),
            ],
          ),
          const SectionHeader('Days away by month'),
          ChoiceChips<int>(
            values: [for (var y = now.year; y > now.year - 3; y--) y],
            selected: _year,
            onSelected: (y) => setState(() => _year = y),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: BarChart(
              height: 150,
              color: context.colors.tertiary,
              points: [
                for (final (i, days) in perMonth.indexed)
                  ChartPoint(
                    Fmt.pattern('MMMMM', DateTime(_year, i + 1)),
                    days.toDouble(),
                  ),
              ],
              format: (v) => v == 0 ? '' : v.toStringAsFixed(0),
            ),
          ),
          const SectionHeader('Where the money went'),
          AppCard(
            child: Row(
              children: [
                DonutChart(
                  size: 132,
                  thickness: 18,
                  points: [
                    for (final k in ActivityKind.values)
                      ChartPoint(k.label, stats.spentOnKind(k), color: k.color),
                  ],
                  center: Text(
                    Fmt.compact(stats.totalSpent),
                    style: context.text.titleLarge,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      for (final k in ActivityKind.values)
                        Row(
                          children: [
                            CircleAvatar(radius: 4, backgroundColor: k.color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                k.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              money(stats.spentOnKind(k), stats.currency),
                              style: context.text.labelLarge,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Records'),
          _Record(
            title: 'Longest trip',
            trip: stats.longest!,
            value: '${stats.longest!.days} days',
          ),
          _Record(
            title: 'Highest daily spend',
            trip: stats.priciest!,
            value:
                '${money(stats.spentOn(stats.priciest!) / stats.priciest!.days, stats.currency)} a day',
          ),
        ],
      ),
    );
  }
}

class _Record extends StatelessWidget {
  const _Record({required this.title, required this.trip, required this.value});

  final String title;
  final Trip trip;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      onTap: () => context.push<void>(TripDetailPage(tripId: trip.id)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.bodySmall),
                Text(trip.title, style: context.text.titleSmall),
              ],
            ),
          ),
          Text(value, style: context.text.titleSmall),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
