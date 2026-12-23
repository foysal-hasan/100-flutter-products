import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/insights.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import 'restaurant_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _months = 6;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Spending')),
    body: CollectionView<FoodOrder>(
      builder: (context, orders) {
        final data = SpendInsights.from(
          orders,
          Clock.now(),
          monthCount: _months,
        );
        final change = data.thisMonth - data.lastMonth;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            ChoiceChips<int>(
              values: const [3, 6],
              selected: _months,
              labelOf: (m) => 'Last $m months',
              onSelected: (m) => setState(() => _months = m),
            ),
            const SizedBox(height: Gap.lg),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(usd(data.total), style: context.text.displaySmall),
                  Text(
                    change == 0
                        ? 'Same as last month so far'
                        : '${usd(change.abs())} ${change > 0 ? 'more' : 'less'} '
                              'than last month so far',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  BarChart(
                    height: 170,
                    highlight: data.months.length - 1,
                    format: (v) => usdWhole(v.round()),
                    points: [
                      for (final (month, cents) in data.months)
                        ChartPoint(Fmt.pattern('MMM', month), cents.toDouble()),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.md,
              children: [
                for (final (label, value) in [
                  ('Orders', '${data.orderCount}'),
                  ('Average', usd(data.average)),
                  ('Saved', usd(data.saved)),
                ])
                  Expanded(
                    child: StatTile(label: label, value: value),
                  ),
              ],
            ),
            if (data.byCuisine.isNotEmpty) ...[
              const SectionHeader('By cuisine'),
              _CuisineSplit(data: data),
              const SectionHeader('Your regulars'),
              OptionGroupCard(
                children: [
                  for (final place in data.topRestaurants.take(4))
                    OptionRow(
                      icon: Icons.storefront_rounded,
                      title: place.name,
                      subtitle: place.orders == 1
                          ? '1 order'
                          : '${place.orders} orders',
                      onTap: () =>
                          context.push<void>(RestaurantPage(id: place.id)),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _CuisineSplit extends StatelessWidget {
  const _CuisineSplit({required this.data});

  final SpendInsights data;

  @override
  Widget build(BuildContext context) {
    final top = data.byCuisine.take(5).toList();
    final rest = data.byCuisine.skip(5).fold(0, (sum, c) => sum + c.$2);
    final slices = [...top, if (rest > 0) ('Other', rest)];
    return AppCard(
      child: Row(
        spacing: Gap.xl,
        children: [
          DonutChart(
            size: 116,
            thickness: 18,
            points: [
              for (final (name, cents) in slices)
                ChartPoint(name, cents.toDouble()),
            ],
          ),
          Expanded(
            child: Column(
              spacing: 7,
              children: [
                for (final (i, (name, cents)) in slices.indexed)
                  Row(
                    spacing: 8,
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: DonutChart.palette[i],
                      ),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall,
                        ),
                      ),
                      Text(
                        Fmt.percent(cents / data.total),
                        style: context.text.labelMedium,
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
