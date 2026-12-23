import 'package:stridemap/core/core.dart';

import '../../domain/race.dart';
import '../../domain/run.dart';
import '../../domain/run_stats.dart';
import '../widgets/metric.dart';
import '../widgets/run_card.dart';
import '../widgets/run_context.dart';
import 'plan_builder_page.dart';
import 'race_form_page.dart';

class RacePage extends StatelessWidget {
  const RacePage({super.key, required this.raceId});

  final String raceId;

  @override
  Widget build(BuildContext context) {
    final race = context.races.where((r) => r.id == raceId).firstOrNull;
    if (race == null) return const Scaffold();
    final now = DateTime.now();
    final unit = context.prefs.unit;
    final days = race.daysLeft(now);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit race',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push<void>(RaceFormPage(race: race)),
          ),
          IconButton(
            tooltip: 'Delete race',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => context
              ..removeWithUndo<Race>(race, 'Race deleted')
              ..pop<void>(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Text(race.name, style: context.text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            [
              if (race.location.isNotEmpty) race.location,
              '${Fmt.date(race.date)} at ${Fmt.time(race.date)}',
            ].join('  ·  '),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            color: context.colors.tertiary,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        days < 0
                            ? 'Finished'
                            : days == 0
                            ? 'Today'
                            : '$days ${days == 1 ? 'day' : 'days'}',
                        style: context.text.displaySmall?.copyWith(
                          color: context.colors.onTertiary,
                        ),
                      ),
                      Text(
                        '${unit.distance(race.distanceKm)} in ${Fmt.clock(Duration(seconds: race.targetSeconds))}',
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.onTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.flag_rounded,
                  size: 52,
                  color: context.colors.onTertiary.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),
          if (days >= 0) ..._upcoming(context, race) else _Result(race: race),
        ],
      ),
    );
  }

  List<Widget> _upcoming(BuildContext context, Race race) {
    final runs = context.runs;
    final prefs = context.prefs;
    final now = DateTime.now();
    final prediction = predictSeconds(runs, race.distanceKm, now);
    final gap = prediction == null ? null : prediction - race.targetSeconds;
    final weeks = weeklyTotals(runs, now, count: 6, firstDay: prefs.firstDay);
    return [
      const SectionHeader('Where you stand'),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MetricGrid(
              columns: 2,
              metrics: [
                Metric(
                  label: 'Predicted time',
                  value: prediction == null
                      ? '--'
                      : Fmt.clock(Duration(seconds: prediction)),
                ),
                Metric(
                  label: 'Pace needed',
                  value: prefs.unit.pace(race.targetPace),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              gap == null
                  ? 'Run at least 3 km to get a prediction.'
                  : gap <= 0
                  ? 'Predicted from recent runs. You are ${formatPace(-gap.toDouble())} inside your target.'
                  : 'Predicted from recent runs. ${formatPace(gap.toDouble())} to find before race day.',
              style: context.text.titleSmall?.copyWith(
                color: gap != null && gap <= 0
                    ? context.colors.tertiary
                    : context.colors.primary,
              ),
            ),
          ],
        ),
      ),
      const SectionHeader('Last six weeks'),
      AppCard(
        child: BarChart(
          height: 140,
          highlight: 5,
          format: (v) => prefs.unit.fromKm(v).round().toString(),
          points: [
            for (final week in weeks)
              ChartPoint(Fmt.pattern('d/M', week.start), week.km),
          ],
        ),
      ),
      if (race.daysLeft(now) > 1) ...[
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => context.push<void>(PlanBuilderPage(raceId: race.id)),
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Build a plan for this race'),
        ),
      ],
    ];
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.race});

  final Race race;

  @override
  Widget build(BuildContext context) {
    final runs = context.runs;
    final cubit = context.read<CollectionCubit<Race>>();
    final result = runs.where((r) => r.id == race.resultRunId).firstOrNull;
    final candidates = resultCandidates(race, runs);
    if (result != null) {
      final gap = result.seconds - race.targetSeconds;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'Result',
            actionLabel: 'Unlink',
            onAction: () => cubit.update(race.withResult(null)),
          ),
          RunCard(run: result),
          const SizedBox(height: 12),
          Text(
            gap <= 0
                ? 'Target beaten by ${Fmt.clock(Duration(seconds: -gap))}'
                : '${Fmt.clock(Duration(seconds: gap))} over target',
            style: context.text.titleMedium?.copyWith(
              color: gap <= 0
                  ? context.colors.tertiary
                  : context.colors.primary,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Result'),
        if (candidates.isEmpty)
          AppCard(
            child: Text(
              'No run of about ${context.prefs.unit.distance(race.distanceKm)} was recorded that day. Log it from Runs, then link it here.',
            ),
          ),
        for (final Run run in candidates)
          InfoRow(
            leading: const Icon(Icons.link_rounded),
            title: run.title,
            subtitle: 'Use as race result',
            onTap: () => cubit.update(race.withResult(run.id)),
          ),
      ],
    );
  }
}
