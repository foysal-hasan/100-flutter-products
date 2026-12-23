import 'package:metricly/core/core.dart';

import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../../domain/product.dart';
import '../board.dart';
import '../widgets/metric_widgets.dart';
import '../widgets/trend_chart.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.id});

  final String id;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _weeks = 12;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Product>>();
    final p = cubit.byId(widget.id);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Product not found',
        ),
      );
    }
    final last = Board.watch(context).lastDay;
    final revenue = p.revenue(_weeks);
    final all = cubit.items.fold(0, (sum, x) => sum + x.revenue(_weeks));
    final rank =
        cubit.items.where((x) => x.revenue(_weeks) > revenue).length + 1;
    final days = p.daysOfStock;
    final average =
        cubit.items.fold<double>(0, (s, x) => s + x.viewToOrder(_weeks)) /
        cubit.items.length;
    final rate = p.viewToOrder(_weeks);
    final units = p.weeklyUnits.skip(p.weeklyUnits.length - _weeks).toList();
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(p.name, style: context.text.headlineSmall),
          const SizedBox(height: 2),
          Text(
            '${p.category} · ${Fmt.money(p.cents / 100)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<int>(
            values: const [4, 12, 26],
            selected: _weeks,
            labelOf: (w) => '$w weeks',
            onSelected: (w) => setState(() => _weeks = w),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Units sold', style: context.text.bodyMedium),
                Row(
                  spacing: 10,
                  children: [
                    Text(
                      Fmt.number(p.units(_weeks)),
                      style: context.text.headlineMedium,
                    ),
                    if (_weeks * 2 <= p.weeklyUnits.length)
                      Delta(Metric.orders, p.trend(_weeks)),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                TrendChart(
                  key: ValueKey(_weeks),
                  metric: Metric.orders,
                  grain: Grain.week,
                  height: 170,
                  lines: [
                    ChartLine('sold', context.colors.primary, [
                      for (final (i, u) in units.indexed)
                        Point(
                          addDays(last, -7 * (units.length - i) + 1),
                          u.toDouble(),
                        ),
                    ]),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Revenue, number $rank',
                  value: Metric.revenue.format(revenue.toDouble()),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Share of the shop',
                  value: Fmt.percent(all == 0 ? 0 : revenue / all, decimals: 1),
                ),
              ),
            ],
          ),
          const SectionHeader('Stock'),
          AppCard(
            child: Row(
              spacing: 14,
              children: [
                Icon(
                  days != null && days < 14
                      ? Icons.warning_amber_rounded
                      : Icons.inventory_2_outlined,
                  color: days != null && days < 14
                      ? context.colors.error
                      : context.colors.primary,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p.stock} left', style: context.text.titleMedium),
                      Text(
                        days == null
                            ? 'Not selling right now'
                            : days < 14
                            ? 'Sold out around ${Fmt.dayMonth(addDays(last, days))}. '
                                  'Reorder now.'
                            : 'Lasts about $days days at the current pace',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('From view to order'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Text(
                  rate >= average
                      ? 'Sells better than most once people see it'
                      : 'Many look, few buy. Check price and photos.',
                  style: context.text.titleSmall,
                ),
                for (final (label, value) in [
                  ('This product', rate),
                  ('Shop average', average),
                ])
                  Column(
                    spacing: 6,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(label)),
                          Text(
                            Fmt.percent(value, decimals: 2),
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                      LinearProgressIndicator(
                        value: (value / (rate > average ? rate : average))
                            .clamp(0.0, 1.0),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        color: value == rate
                            ? context.colors.primary
                            : context.colors.onSurfaceVariant,
                        backgroundColor: context.colors.outlineVariant,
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
