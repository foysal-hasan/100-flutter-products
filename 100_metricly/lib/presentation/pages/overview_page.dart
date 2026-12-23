import 'package:metricly/core/core.dart';

import '../../domain/insight.dart';
import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/metric_widgets.dart';
import '../widgets/tone.dart';
import '../widgets/trend_chart.dart';
import 'alerts_page.dart';
import 'board_settings.dart';
import 'customize_page.dart';
import 'metric_page.dart';
import 'report_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final prefs = board.prefs;
    final period = Period.lastDays(prefs.days, board.lastDay);
    final before = prefs.compare.of(period);
    final main = prefs.cards.first;
    final value = total(inPeriod(board.stats, period), main);
    final goals = context.watch<CollectionCubit<Goal>>().items;
    final pinned = context
        .watch<CollectionCubit<SavedReport>>()
        .items
        .where((r) => r.pinned)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Metricly'),
        actions: [
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const AlertsPage()),
            icon: Badge.count(
              count: board.unseenHits,
              isLabelVisible: board.unseenHits > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const BoardSettings()),
            icon: Avatar(board.myName, size: 30),
          ),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: CollectionView<DailyStat>(
        empty: const EmptyState(
          icon: Icons.show_chart_rounded,
          title: 'No results yet',
          message: 'The first day of data appears here tomorrow.',
        ),
        builder: (context, _) => RefreshIndicator(
          onRefresh: context.read<CollectionCubit<DailyStat>>().load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              ChoiceChips<int>(
                values: const [7, 30, 90, 365],
                selected: prefs.days,
                labelOf: (d) => d == 365 ? '1 year' : '$d days',
                onSelected: (d) =>
                    context.read<PrefsCubit>().save(prefs.copyWith(days: d)),
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(main.label, style: context.text.bodyMedium),
                    Row(
                      spacing: 10,
                      children: [
                        Flexible(
                          child: FittedBox(
                            child: Text(
                              main.format(value),
                              style: context.text.displaySmall,
                            ),
                          ),
                        ),
                        if (before != null)
                          Delta(
                            main,
                            change(
                              value,
                              total(inPeriod(board.stats, before), main),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      period.label,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Gap.md),
                    TrendChart(
                      key: ValueKey('${main.name}-${prefs.days}'),
                      metric: main,
                      grain: prefs.days > 100 ? Grain.week : Grain.day,
                      notes: context.watch<CollectionCubit<Annotation>>().items,
                      lines: [
                        ChartLine(
                          'now',
                          context.colors.primary,
                          board.line(
                            main,
                            period,
                            grain: prefs.days > 100 ? Grain.week : Grain.day,
                          ),
                        ),
                      ],
                      before:
                          before == null ||
                              before.start.isBefore(board.firstDay)
                          ? null
                          : board.line(
                              main,
                              before,
                              grain: prefs.days > 100 ? Grain.week : Grain.day,
                            ),
                    ),
                  ],
                ),
              ),
              _Findings(board, period),
              SectionHeader(
                'Key figures',
                actionLabel: 'Customise',
                onAction: () => context.push<void>(const CustomizePage()),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 132,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: prefs.cards.length,
                itemBuilder: (_, i) =>
                    KpiCard(prefs.cards[i], period: period, before: before),
              ),
              if (goals.isNotEmpty) ...[
                const SectionHeader('Goals'),
                for (final g in goals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GoalCard(g),
                  ),
              ],
              if (pinned.isNotEmpty) ...[
                const SectionHeader('Pinned reports'),
                for (final r in pinned)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportCard(r),
                  ),
              ],
              const SizedBox(height: Gap.sm),
              Text(
                'Complete days up to ${Fmt.date(board.lastDay)}',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unusual days in the visible period, newest first.
class _Findings extends StatelessWidget {
  const _Findings(this.board, this.period);

  final Board board;
  final Period period;

  @override
  Widget build(BuildContext context) {
    final found = [
      for (final m in const [
        Metric.revenue,
        Metric.visitors,
        Metric.conversion,
      ])
        ...findAnomalies(
          board.stats,
          m,
          period.days > 90 ? Period.lastDays(90, board.lastDay) : period,
        ),
    ]..sort((a, b) => b.point.date.compareTo(a.point.date));
    if (found.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Worth a look'),
        Card(
          child: Column(
            children: [
              for (final (i, a) in found.take(3).indexed) ...[
                if (i > 0) const Divider(indent: 56),
                ListTile(
                  leading: Icon(
                    a.difference > 0
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: context.tone(
                      a.isGood
                          ? const Color(0xFF15803D)
                          : const Color(0xFFDC2626),
                    ),
                  ),
                  title: Text(
                    '${a.metric.label} ${changeText(a.difference)} on '
                    '${Fmt.weekday(a.point.date)}',
                    style: context.text.titleSmall,
                  ),
                  subtitle: Text(
                    '${a.metric.format(a.point.value)}, usually '
                    '${a.metric.format(a.expected)}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(MetricPage(metric: a.metric)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
