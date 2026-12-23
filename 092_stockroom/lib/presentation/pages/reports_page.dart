import 'package:flutter/services.dart';
import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../../domain/report.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/category_style.dart';
import '../widgets/flow_chart.dart';
import '../widgets/product_row.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  var _class = AbcClass.a;

  static const _abcText = {
    AbcClass.a: 'Top 80% of outgoing value. Never run out of these.',
    AbcClass.b: 'The next 15%. Check monthly.',
    AbcClass.c: 'Slow or idle. Keep stock lean.',
  };

  void _export(List<Product> products) {
    final locations = context.read<CollectionCubit<Location>>().items;
    Clipboard.setData(ClipboardData(text: stockCsv(products, locations)));
    context.toast('${products.length} items copied as CSV');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Reports'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Copy stock list as CSV',
            onPressed: () =>
                _export(context.read<CollectionCubit<Product>>().items),
            icon: const Icon(Icons.file_download_outlined),
          ),
        ),
      ],
    ),
    body: CollectionView<Product>(
      builder: (context, products) {
        final now = DateTime.now();
        final movements = context.watch<CollectionCubit<Movement>>().items;
        final cost = products.fold<double>(0, (s, p) => s + p.costValue);
        final retail = products.fold<double>(0, (s, p) => s + p.retailValue);
        final groups = abcAnalysis(products, movements, now);
        final dead = deadStock(products, movements, now);
        final deadValue = dead.fold<double>(0, (s, p) => s + p.costValue);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            _Valuation(products: products, cost: cost),
            const SizedBox(height: 12),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Retail value',
                    value: context.money(retail, decimals: 0),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Margin',
                    value: Fmt.percent(
                      retail == 0 ? 0 : (retail - cost) / retail,
                    ),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Dead stock',
                    value: context.money(deadValue, decimals: 0),
                    color: context.colors.tertiary,
                  ),
                ),
              ],
            ),
            const SectionHeader('Units in and out, 14 days'),
            AppCard(child: FlowChart(dailyFlow(movements, now, days: 14))),
            const SectionHeader('ABC analysis, 90 days'),
            SegmentedButton<AbcClass>(
              showSelectedIcon: false,
              segments: [
                for (final c in AbcClass.values)
                  ButtonSegment(
                    value: c,
                    label: Text(
                      '${c.name.toUpperCase()} (${groups[c]!.length})',
                    ),
                  ),
              ],
              selected: {_class},
              onSelectionChanged: (s) => setState(() => _class = s.first),
            ),
            const SizedBox(height: 10),
            Muted(_abcText[_class]!),
            const SizedBox(height: 10),
            if (groups[_class]!.isNotEmpty)
              RowGroup(
                children: [
                  for (final p in groups[_class]!.take(8)) ProductRow(p),
                ],
              ),
            if (dead.isNotEmpty) ...[
              const SectionHeader('Not sold for 60 days'),
              RowGroup(
                children: [
                  for (final p in dead.take(5))
                    ProductRow(
                      p,
                      trailing: Text(
                        context.money(p.costValue, decimals: 0),
                        style: context.text.titleSmall,
                      ),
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

class _Valuation extends StatelessWidget {
  const _Valuation({required this.products, required this.cost});

  final List<Product> products;
  final double cost;

  @override
  Widget build(BuildContext context) {
    final values = {
      for (final c in productCategories)
        c: products
            .where((p) => p.category == c)
            .fold<double>(0, (s, p) => s + p.costValue),
    };
    return AppCard(
      child: Row(
        spacing: 18,
        children: [
          DonutChart(
            size: 132,
            thickness: 18,
            points: [
              for (final MapEntry(:key, :value) in values.entries)
                ChartPoint(key, value, color: categoryColor(key)),
            ],
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.money(cost, decimals: 0),
                  style: context.text.titleMedium,
                ),
                Text('at cost', style: context.text.labelSmall),
              ],
            ),
          ),
          Expanded(
            child: Column(
              spacing: 9,
              children: [
                for (final MapEntry(:key, :value) in values.entries)
                  Row(
                    children: [
                      Expanded(child: Legend(key, categoryColor(key))),
                      Text(
                        context.money(value, decimals: 0),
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
