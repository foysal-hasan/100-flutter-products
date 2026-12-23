import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/insight.dart';
import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../widgets/diverging_bars.dart';
import '../widgets/metric_widgets.dart';
import '../widgets/tone.dart';
import '../widgets/trend_chart.dart';
import 'explore_page.dart';
import 'note_form.dart';

/// Everything about one metric: trend, forecast, causes and patterns.
class MetricPage extends StatefulWidget {
  const MetricPage({super.key, required this.metric});

  final Metric metric;

  @override
  State<MetricPage> createState() => _MetricPageState();
}

class _MetricPageState extends State<MetricPage> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;
    final board = Board.watch(context);
    final notes = context.watch<CollectionCubit<Annotation>>().items;
    final period = Period.lastDays(_days, board.lastDay);
    final daily = board.line(metric, period);
    final now = total(inPeriod(board.stats, period), metric);
    final before = total(inPeriod(board.stats, period.previous), metric);
    final ordered = [...daily]..sort((a, b) => a.value.compareTo(b.value));
    final anomalies = findAnomalies(board.stats, metric, period).reversed;
    final ahead = metric.isAdditive
        ? forecast(board.stats, metric, board.lastDay, _days ~/ 4)
        : const <Point>[];
    final pattern = weekdayPattern(daily);
    return Scaffold(
      appBar: AppBar(
        title: Text(metric.label),
        actions: [
          if (board.can(Permission.annotate))
            IconButton(
              tooltip: 'Add a note',
              onPressed: () => context.sheet<void>((_) => const NoteForm()),
              icon: const Icon(Icons.flag_outlined),
            ),
          IconButton(
            tooltip: 'Explore',
            onPressed: () => context.push<void>(
              ExplorePage(
                initial: Query(metric: metric, days: _days),
              ),
            ),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            metric.meaning,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<int>(
            values: const [14, 30, 90],
            selected: _days,
            labelOf: (d) => '$d days',
            onSelected: (d) => setState(() => _days = d),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Flexible(
                      child: FittedBox(
                        child: Text(
                          metric.format(now),
                          style: context.text.headlineMedium,
                        ),
                      ),
                    ),
                    Delta(metric, change(now, before)),
                  ],
                ),
                const SizedBox(height: Gap.md),
                TrendChart(
                  key: ValueKey(_days),
                  metric: metric,
                  height: 210,
                  notes: notes,
                  forecast: ahead,
                  lines: [ChartLine('now', context.colors.primary, daily)],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Row(
            spacing: Gap.sm,
            children: [
              for (final (label, point) in [
                (
                  'Best day',
                  metric.lowerIsBetter ? ordered.first : ordered.last,
                ),
                (
                  'Weakest day',
                  metric.lowerIsBetter ? ordered.last : ordered.first,
                ),
              ])
                Expanded(
                  child: StatTile(
                    label: '$label, ${Fmt.dayMonth(point.date)}',
                    value: metric.format(point.value),
                  ),
                ),
            ],
          ),
          if (metric.isAdditive) ...[
            const SectionHeader('What changed'),
            AppCard(
              child: DivergingBars(
                metric: metric,
                drivers: drivers(board.stats, metric, period, period.previous),
              ),
            ),
          ],
          const SectionHeader('Best days of the week'),
          AppCard(
            child: BarChart(
              height: 130,
              highlight: pattern.indexOf(
                pattern.reduce(
                  (a, b) => metric.lowerIsBetter == (a < b) ? a : b,
                ),
              ),
              format: metric.short,
              points: [
                for (final (i, v) in pattern.indexed)
                  ChartPoint(
                    const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i],
                    v,
                  ),
              ],
            ),
          ),
          const SectionHeader('Unusual days'),
          if (anomalies.isEmpty)
            const Text('Every day was within its normal range.'),
          for (final a in anomalies)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                a.difference > 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: context.tone(
                  a.isGood ? const Color(0xFF15803D) : const Color(0xFFDC2626),
                ),
              ),
              title: Text(
                '${Fmt.weekday(a.point.date)}: ${metric.format(a.point.value)}',
              ),
              subtitle: Text(
                notes
                        .where((n) => n.date.isSameDay(a.point.date))
                        .firstOrNull
                        ?.text ??
                    'Usually ${metric.format(a.expected)}',
              ),
              trailing: Delta(metric, a.difference),
            ),
        ],
      ),
    );
  }
}
