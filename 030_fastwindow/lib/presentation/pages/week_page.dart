import 'package:fastwindow/core/core.dart';

import '../../domain/fast_stats.dart';
import '../widgets/fast_context.dart';
import '../widgets/fast_row.dart';
import '../widgets/layout.dart';

/// Recap of one week from Monday to Sunday.
class WeekPage extends StatelessWidget {
  const WeekPage({super.key, required this.monday});

  final DateTime monday;

  @override
  Widget build(BuildContext context) {
    final end = DateTime(monday.year, monday.month, monday.day + 7);
    final fasts = endedSince(
      context.fasts,
      monday,
    ).where((f) => f.end!.isBefore(end)).toList();
    final average = averageHours(fasts);
    final rate = goalRate(fasts);
    return Scaffold(
      appBar: AppBar(title: Text('Week of ${Fmt.dayMonth(monday)}')),
      body: fasts.isEmpty
          ? const EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No fasts this week',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                AppCard(
                  child: Column(
                    children: [
                      MetricGrid(
                        metrics: [
                          Metric(label: 'Fasts', value: '${fasts.length}'),
                          Metric(
                            label: 'Average',
                            value: '${average!.toStringAsFixed(1)} h',
                          ),
                          Metric(
                            label: 'Goals reached',
                            value: Fmt.percent(rate!),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      BarChart(
                        height: 130,
                        format: (v) => v == 0 ? '' : v.toStringAsFixed(1),
                        points: [
                          for (final (i, hours) in hoursByWeekday(
                            fasts,
                          ).indexed)
                            ChartPoint(
                              const [
                                'Mo',
                                'Tu',
                                'We',
                                'Th',
                                'Fr',
                                'Sa',
                                'Su',
                              ][i],
                              hours ?? 0,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final fast in fasts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FastRow(fast: fast),
                  ),
              ],
            ),
    );
  }
}
