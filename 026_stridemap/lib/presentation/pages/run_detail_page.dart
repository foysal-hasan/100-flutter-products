import 'dart:math' as math;

import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/run_stats.dart';
import '../widgets/fields.dart';
import '../widgets/metric.dart';
import '../widgets/route_map.dart';
import '../widgets/run_context.dart';
import 'record_page.dart';
import 'route_page.dart';
import 'run_form_page.dart';
import 'shoe_page.dart';

class RunDetailPage extends StatelessWidget {
  const RunDetailPage({super.key, required this.runId});

  final String runId;

  void _delete(BuildContext context, Run run) {
    context
      ..removeWithUndo<Run>(run, 'Run deleted')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final runs = context.runs;
    final prefs = context.prefs;
    final run = runs.where((r) => r.id == runId).firstOrNull;
    if (run == null) return const Scaffold();
    final before = runs.where((r) => r.startedAt.isBefore(run.startedAt));
    final records = newRecords(run, before);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit run',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push<void>(RunFormPage.edit(run)),
          ),
          IconButton(
            tooltip: 'Delete run',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, run),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (!run.isManual)
            SizedBox(
              height: 250,
              child: RouteMap(seed: run.routeSeed, splits: run.splits),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Pill(
                      run.type.label,
                      icon: runTypeIcon(run.type),
                      color: runTypeColor(run.type),
                    ),
                    if (run.isNegativeSplit) ...[
                      const SizedBox(width: 8),
                      Pill(
                        'Negative split',
                        icon: Icons.trending_up_rounded,
                        color: context.colors.tertiary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(run.title, style: context.text.headlineMedium),
                const SizedBox(height: 2),
                Text(
                  '${Fmt.weekday(run.startedAt)} at ${Fmt.time(run.startedAt)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                AppCard(
                  child: MetricGrid(
                    metrics: [
                      Metric(
                        label: 'Distance',
                        value: prefs.unit.distance(run.distanceKm, decimals: 2),
                      ),
                      Metric(
                        label: 'Time',
                        value: Fmt.clock(Duration(seconds: run.seconds)),
                      ),
                      Metric(
                        label: 'Pace /${prefs.unit.label}',
                        value: prefs.unit.paceValue(run.paceSeconds),
                      ),
                      Metric(label: 'Climb', value: '${run.elevationGain} m'),
                      Metric(
                        label: 'Calories, est.',
                        value: '${run.calories(prefs.weightKg)}',
                      ),
                      Metric(
                        label: 'Avg heart rate',
                        value: run.heartRate == null
                            ? '--'
                            : '${run.heartRate}',
                      ),
                    ],
                  ),
                ),
                for (final record in records) ...[
                  const SizedBox(height: 10),
                  InfoRow(
                    leading: Icon(
                      Icons.emoji_events_rounded,
                      color: runTypeColor(RunType.race),
                      size: 30,
                    ),
                    title: '${record.km} km best at the time',
                    subtitle: Fmt.clock(Duration(seconds: record.seconds)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push<void>(RecordPage(km: record.km)),
                  ),
                ],
                if (run.splits.isNotEmpty) ...[
                  const SectionHeader('Kilometre splits'),
                  _Splits(run: run),
                ],
                if (run.elevation.length > 2) ...[
                  const SectionHeader('Elevation'),
                  AppCard(
                    child: LineChart(
                      height: 110,
                      color: context.colors.tertiary,
                      values: [for (final m in run.elevation) m.toDouble()],
                      labels: [
                        'Start',
                        '${run.elevation.reduce(math.min)} to ${run.elevation.reduce(math.max)} m',
                        prefs.unit.distance(run.distanceKm),
                      ],
                    ),
                  ),
                ],
                const SectionHeader('Details'),
                _Details(run: run),
                if (run.notes.isNotEmpty) ...[
                  const SectionHeader('Notes'),
                  AppCard(
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(run.notes, style: context.text.bodyLarge),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final shoe = context.shoes.where((s) => s.id == run.shoeId).firstOrNull;
    final route = context.savedRoutes
        .where((r) => r.id == run.routeId)
        .firstOrNull;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.local_fire_department_outlined),
            title: const Text('Effort'),
            trailing: Text(
              effortLabels[(run.effort - 1).clamp(0, 4)],
              style: context.text.labelLarge,
            ),
          ),
          if (shoe != null)
            ListTile(
              leading: CircleAvatar(
                radius: 12,
                backgroundColor: Color(shoe.color),
              ),
              title: Text('${shoe.brand} ${shoe.name}'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(ShoePage(shoeId: shoe.id)),
            ),
          if (route != null)
            ListTile(
              leading: const Icon(Icons.route_outlined),
              title: Text(route.name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(RoutePage(routeId: route.id)),
            )
          else if (!run.isManual)
            ListTile(
              leading: const Icon(Icons.add_road_rounded),
              title: const Text('Save this route'),
              onTap: () => saveRouteOf(context, run),
            ),
        ],
      ),
    );
  }
}

class _Splits extends StatelessWidget {
  const _Splits({required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final fastest = run.splits.reduce(math.min);
    final slowest = run.splits.reduce(math.max);
    final range = math.max(1, slowest - fastest);
    return AppCard(
      child: Column(
        spacing: 9,
        children: [
          for (final (i, split) in run.splits.indexed)
            Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text('${i + 1}', style: context.text.labelLarge),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 1 - 0.45 * (split - fastest) / range,
                      child: Container(
                        height: 16,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Color.lerp(
                            context.colors.tertiary,
                            context.colors.primary,
                            (split - fastest) / range,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    formatPace(split.toDouble()),
                    textAlign: TextAlign.end,
                    style: context.text.labelLarge?.copyWith(
                      color: split == fastest ? context.colors.tertiary : null,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
