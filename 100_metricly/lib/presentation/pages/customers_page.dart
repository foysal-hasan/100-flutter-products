import 'package:metricly/core/core.dart';

import '../../domain/insight.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../widgets/metric_widgets.dart';
import '../widgets/retention_grid.dart';

/// How visitors become customers, and whether they come back.
class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Funnel'),
            Tab(text: 'Retention'),
          ],
        ),
      ),
      body: const TabBarView(children: [_FunnelTab(), _RetentionTab()]),
    ),
  );
}

class _FunnelTab extends StatefulWidget {
  const _FunnelTab();

  @override
  State<_FunnelTab> createState() => _FunnelTabState();
}

class _FunnelTabState extends State<_FunnelTab> {
  Channel? _channel;
  Device? _device;

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final period = Period.lastDays(30, board.lastDay);
    List<FunnelStep> steps(Period p) =>
        funnel(inPeriod(board.stats, p, channel: _channel, device: _device));
    return CollectionView<DailyStat>(
      builder: (context, _) {
        final now = steps(period);
        final before = steps(period.previous);
        final leak = biggestLeak(now);
        final leakIndex = now.indexOf(leak);
        final value = total(
          inPeriod(board.stats, period, channel: _channel, device: _device),
          Metric.orderValue,
        );
        final gain =
            now[leakIndex - 1].count *
            0.01 *
            (leak.count == 0 ? 0 : now.last.count / leak.count) *
            value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            ChoiceChips<Channel?>(
              values: const [null, ...Channel.values],
              selected: _channel,
              labelOf: (c) => c?.label ?? 'All channels',
              onSelected: (c) => setState(() => _channel = c),
            ),
            const SizedBox(height: Gap.sm),
            ChoiceChips<Device?>(
              values: const [null, ...Device.values],
              selected: _device,
              labelOf: (d) => d?.label ?? 'All devices',
              onSelected: (d) => setState(() => _device = d),
            ),
            const SizedBox(height: Gap.lg),
            AppCard(
              child: Column(
                children: [
                  for (final (i, s) in now.indexed)
                    _Step(
                      step: s,
                      before: before[i],
                      isFirst: i == 0,
                      isLeak: s == leak,
                    ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            AppCard(
              color: context.colors.primary.withValues(alpha: 0.10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    'Most people leave before "${leak.label.toLowerCase()}"',
                    style: context.text.titleMedium,
                  ),
                  Text(
                    'If one more in a hundred went on, you would earn about '
                    '${Metric.revenue.format(gain)} more a month.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Text(
              '${period.label}, compared with the 30 days before',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.step,
    required this.before,
    required this.isFirst,
    required this.isLeak,
  });

  final FunnelStep step;
  final FunnelStep before;
  final bool isFirst;
  final bool isLeak;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!isFirst)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 6,
            children: [
              Icon(
                Icons.south_rounded,
                size: 15,
                color: isLeak
                    ? context.colors.error
                    : context.colors.onSurfaceVariant,
              ),
              Expanded(
                child: Text(
                  '${Fmt.percent(step.ofPrevious, decimals: 1)} went on'
                  '${isLeak ? ', the biggest leak' : ''}',
                  style: context.text.bodySmall?.copyWith(
                    color: isLeak
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Delta(
                Metric.conversion,
                change(step.ofPrevious, before.ofPrevious),
              ),
            ],
          ),
        ),
      Row(
        children: [
          Expanded(child: Text(step.label, style: context.text.titleSmall)),
          Text(Fmt.number(step.count), style: context.text.titleSmall),
        ],
      ),
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: step.ofFirst.clamp(0.012, 1.0),
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              color: context.colors.primary,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(4),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _RetentionTab extends StatelessWidget {
  const _RetentionTab();

  @override
  Widget build(BuildContext context) => CollectionView<Cohort>(
    empty: const EmptyState(
      icon: Icons.grid_on_rounded,
      title: 'Not enough history',
      message: 'Retention needs two months of orders.',
    ),
    builder: (context, cohorts) {
      final sorted = [...cohorts]..sort((a, b) => a.month.compareTo(b.month));
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            spacing: Gap.sm,
            children: [
              for (final m in const [1, 3, 6])
                Expanded(
                  child: StatTile(
                    label: m == 1 ? '1 month later' : '$m months',
                    value: averageRetention(sorted, m) == null
                        ? '-'
                        : Fmt.percent(averageRetention(sorted, m)!),
                  ),
                ),
            ],
          ),
          const SectionHeader('Who orders again'),
          RetentionGrid(sorted),
          const SizedBox(height: Gap.md),
          Text(
            'Each row is one month of new customers. Darker means more of them '
            'ordered again that many months later. Tap a cell for the numbers.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      );
    },
  );
}
