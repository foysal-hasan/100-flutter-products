import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/run_stats.dart';
import '../widgets/metric.dart';
import '../widgets/run_context.dart';
import 'record_page.dart';
import 'run_detail_page.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  int _weeks = 8;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress')),
    body: CollectionView<Run>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to chart yet',
        message: 'Your trends and records appear after the first run.',
      ),
      builder: (context, runs) {
        final prefs = context.prefs;
        final now = DateTime.now();
        final weeks = weeklyTotals(
          runs,
          now,
          count: _weeks,
          firstDay: prefs.firstDay,
        );
        final period = runs
            .where((r) => !r.startedAt.isBefore(weeks.first.start))
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<int>(
              values: const [4, 8, 12],
              selected: _weeks,
              labelOf: (n) => '$n weeks',
              onSelected: (n) => setState(() => _weeks = n),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetricGrid(
                    metrics: [
                      Metric(
                        label: 'Distance',
                        value: prefs.unit.distance(
                          totalKm(period),
                          decimals: 0,
                        ),
                      ),
                      Metric(
                        label: 'Time',
                        value:
                            '${(totalSeconds(period) / 3600).toStringAsFixed(1)} h',
                      ),
                      Metric(label: 'Runs', value: '${period.length}'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  BarChart(
                    height: 150,
                    highlight: _weeks - 1,
                    format: _weeks > 8
                        ? null
                        : (v) => prefs.unit.fromKm(v).round().toString(),
                    points: [
                      for (final (i, week) in weeks.indexed)
                        ChartPoint(
                          _weeks > 8 && i.isOdd
                              ? ''
                              : Fmt.pattern('d/M', week.start),
                          week.km,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _LoadCard(change: loadChange(runs, now)),
            const SectionHeader('Personal records'),
            _Records(runs: runs),
            if (period.isNotEmpty) ...[
              const SectionHeader('Mix of training'),
              _TypeMix(runs: period),
            ],
          ],
        );
      },
    ),
  );
}

class _LoadCard extends StatelessWidget {
  const _LoadCard({required this.change});

  final double? change;

  @override
  Widget build(BuildContext context) {
    final value = change;
    return InfoRow(
      leading: Icon(
        value == null || value.abs() < 0.1
            ? Icons.trending_flat_rounded
            : value > 0
            ? Icons.trending_up_rounded
            : Icons.trending_down_rounded,
        size: 32,
        color: context.colors.tertiary,
      ),
      title: value == null
          ? 'Building your baseline'
          : value.abs() < 0.1
          ? 'In line with your usual week'
          : '${Fmt.percent(value.abs())} ${value > 0 ? 'above' : 'below'} your usual week',
      subtitle: 'Last 7 days against the average of the 4 weeks before.',
    );
  }
}

class _Records extends StatelessWidget {
  const _Records({required this.runs});

  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final longest = longestRun(runs);
    final unit = context.prefs.unit;
    return Card(
      child: Column(
        children: [
          if (longest != null)
            ListTile(
              leading: Icon(
                Icons.landscape_rounded,
                color: runTypeColor(RunType.long),
              ),
              title: const Text('Longest run'),
              subtitle: Text(longest.title),
              trailing: Text(
                unit.distance(longest.distanceKm),
                style: context.text.titleMedium,
              ),
              onTap: () => context.push<void>(RunDetailPage(runId: longest.id)),
            ),
          for (final km in recordDistances)
            if (bestEffort(runs, km) case final best)
              ListTile(
                enabled: best != null,
                leading: Icon(
                  Icons.military_tech_rounded,
                  color: best == null
                      ? context.colors.outline
                      : runTypeColor(RunType.race),
                ),
                title: Text('$km km'),
                subtitle: Text(
                  best == null
                      ? 'Not run yet'
                      : '${unit.pace(best.pace)}, ${Fmt.dayMonth(best.run.startedAt)}',
                ),
                trailing: Text(
                  best == null
                      ? '--'
                      : Fmt.clock(Duration(seconds: best.seconds)),
                  style: context.text.titleMedium,
                ),
                onTap: () => context.push<void>(RecordPage(km: km)),
              ),
        ],
      ),
    );
  }
}

class _TypeMix extends StatelessWidget {
  const _TypeMix({required this.runs});

  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final mix = kmByType(runs);
    final total = totalKm(runs);
    return AppCard(
      child: Row(
        children: [
          DonutChart(
            size: 116,
            thickness: 18,
            points: [
              for (final MapEntry(key: type, value: km) in mix.entries)
                ChartPoint(type.label, km, color: runTypeColor(type)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              spacing: 8,
              children: [
                for (final MapEntry(key: type, value: km) in mix.entries)
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: runTypeColor(type),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(type.label)),
                      Text(
                        Fmt.percent(km / total),
                        style: context.text.labelLarge,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
