import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/fast_stats.dart';
import '../widgets/fast_context.dart';
import '../widgets/layout.dart';
import 'challenges_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 30;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Insights'),
      actions: [
        IconButton(
          tooltip: 'Challenges',
          onPressed: () => context.push<void>(const ChallengesPage()),
          icon: const Icon(Icons.flag_outlined),
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<Fast>(
      builder: (context, all) {
        final now = DateTime.now();
        final from = DateTime(now.year, now.month, now.day - _days + 1);
        final fasts = endedSince(all, from);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<int>(
              values: const [7, 30, 90],
              selected: _days,
              labelOf: (d) => '$d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SizedBox(height: 14),
            if (fasts.isEmpty)
              const EmptyState(
                icon: Icons.insights_rounded,
                title: 'Nothing to compare yet',
                message: 'Finish a fast to see your rhythm here.',
              )
            else ...[
              _StreakCard(
                streak: goalStreak(completedFasts(all), now, context.schedule),
                rate: goalRate(fasts)!,
                count: fasts.length,
              ),
              const SizedBox(height: 12),
              _TrendCard(fasts: fasts),
              const SectionHeader('Your rhythm'),
              _RhythmCard(fasts: fasts),
              const SectionHeader('By day of the week'),
              AppCard(
                child: BarChart(
                  height: 140,
                  format: (v) => v == 0 ? '' : v.toStringAsFixed(1),
                  points: [
                    for (final (i, hours) in hoursByWeekday(fasts).indexed)
                      ChartPoint(
                        const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'][i],
                        hours ?? 0,
                      ),
                  ],
                ),
              ),
              const SectionHeader('How it feels'),
              _FeelingCard(fasts: fasts),
            ],
          ],
        );
      },
    ),
  );
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.streak,
    required this.rate,
    required this.count,
  });

  final int streak;
  final double rate;
  final int count;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(18),
    child: Row(
      children: [
        Text(
          '$streak',
          style: context.text.displayLarge?.copyWith(
            fontSize: 76,
            height: 1,
            color: context.colors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                streak == 1 ? 'day at your goal' : 'days at your goal in a row',
                style: context.text.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '$count fasts, ${Fmt.percent(rate)} reached the goal. Rest days do not count against you.',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.fasts});

  final List<Fast> fasts;

  @override
  Widget build(BuildContext context) {
    final ordered = fasts.reversed.toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${averageHours(fasts)!.toStringAsFixed(1)} hours on average',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 14),
          if (ordered.length > 1)
            LineChart(
              height: 120,
              values: [
                for (final f in ordered) f.elapsed(f.end!).inMinutes / 60,
              ],
              labels: [
                Fmt.dayMonth(ordered.first.end!),
                Fmt.dayMonth(ordered.last.end!),
              ],
            ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.fasts});

  final List<Fast> fasts;

  @override
  Widget build(BuildContext context) {
    final start = usualStart(fasts);
    final window = averageWindow(fasts);
    return AppCard(
      child: MetricGrid(
        metrics: [
          Metric(
            label: 'Usual start',
            value: start == null ? '--' : clockOf(start.minutes),
          ),
          Metric(
            label: 'Give or take',
            value: start == null ? '--' : '${start.spread} min',
          ),
          Metric(
            label: 'Eating window',
            value: window == null ? '--' : formatHours(window),
          ),
        ],
      ),
    );
  }
}

class _FeelingCard extends StatelessWidget {
  const _FeelingCard({required this.fasts});

  final List<Fast> fasts;

  @override
  Widget build(BuildContext context) {
    final split = feelingByLength(fasts);
    final counts = {
      for (final feeling in Feeling.values)
        feeling: fasts.where((f) => f.feeling == feeling).length,
    };
    final shorter = split.shorter;
    final longer = split.longer;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final MapEntry(key: feeling, value: count) in counts.entries)
                Column(
                  children: [
                    Icon(
                      feelingIcon(feeling),
                      size: 34,
                      color: count == 0
                          ? context.colors.outlineVariant
                          : feelingColor(feeling),
                    ),
                    Text('$count', style: context.text.titleSmall),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            shorter == null || longer == null
                ? 'Rate a few shorter and longer fasts to compare them.'
                : (longer - shorter).abs() < 0.3
                ? 'Fasts under and over 16 hours feel about the same.'
                : longer > shorter
                ? 'Fasts over 16 hours have felt easier than shorter ones.'
                : 'Fasts under 16 hours have felt easier than longer ones.',
            style: context.text.bodyLarge,
          ),
        ],
      ),
    );
  }
}
