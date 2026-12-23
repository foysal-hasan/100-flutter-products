import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../market_context.dart';
import '../widgets/range_selector.dart';
import '../widgets/change_text.dart';
import '../widgets/comparison_chart.dart';

/// Relative performance and key figures of two stocks side by side.
class ComparePage extends StatefulWidget {
  const ComparePage({super.key, required this.first});

  final String first;

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  late String _a = widget.first;
  String? _b;
  ChartRange _range = ChartRange.half;

  static const _colors = [Color(0xFF3FC47C), Color(0xFFE5A83B)];

  Future<void> _pick(List<Stock> stocks, {required bool isFirst}) async {
    final symbol = await context.sheet<String>(
      (context) => Column(
        children: [
          for (final s in stocks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: TickerBadge(s.id),
              title: Text(s.id),
              subtitle: Text(s.name),
              onTap: () => context.pop(s.id),
            ),
        ],
      ),
    );
    if (symbol == null || !mounted) return;
    setState(() => isFirst ? _a = symbol : _b = symbol);
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final a = market[_a];
    // The largest company of the same sector is the most useful opponent.
    final rivals = market.values.where((s) => s.id != _a).toList()
      ..sort((x, y) {
        if ((x.sector == a?.sector) != (y.sector == a?.sector)) {
          return x.sector == a?.sector ? -1 : 1;
        }
        return y.marketCap.compareTo(x.marketCap);
      });
    final b = market[_b] ?? rivals.firstOrNull;
    if (a == null || b == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Compare')),
        body: const EmptyState(
          icon: Icons.ssid_chart_rounded,
          title: 'Nothing to compare',
        ),
      );
    }
    String pe(Stock s) => s.peRatio?.toStringAsFixed(1) ?? 'No profit';
    double change(Stock s) => changeOver(s.closes(_range));
    return Scaffold(
      appBar: AppBar(title: const Text('Compare')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            spacing: Gap.sm,
            children: [
              for (final (i, s) in [a, b].indexed)
                Expanded(
                  child: AppCard(
                    onTap: () => _pick(
                      market.values
                          .where((o) => o.id != a.id && o.id != b.id)
                          .toList(),
                      isFirst: i == 0,
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: _colors[i],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.id,
                                style: context.text.titleMedium,
                              ),
                            ),
                            const Icon(Icons.expand_more_rounded, size: 18),
                          ],
                        ),
                        Caption(s.name),
                        const SizedBox(height: 6),
                        ChangeText(change(s), style: context.text.titleMedium),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          ComparisonChart(
            series: [
              (values: a.closes(_range), color: _colors[0]),
              (values: b.closes(_range), color: _colors[1]),
            ],
          ),
          const SizedBox(height: Gap.md),
          RangeSelector(
            selected: _range,
            onSelected: (range) => setState(() => _range = range),
          ),
          const SizedBox(height: Gap.lg),
          for (final (label, left, right) in [
            ('Price', Fmt.money(a.price), Fmt.money(b.price)),
            ('Today', signedPercent(a.dayChange), signedPercent(b.dayChange)),
            (
              'Market value',
              '\$${Fmt.compact(a.marketCap)}',
              '\$${Fmt.compact(b.marketCap)}',
            ),
            ('Price to earnings', pe(a), pe(b)),
            (
              'Dividend yield',
              Fmt.percent(a.dividendYield, decimals: 2),
              Fmt.percent(b.dividendYield, decimals: 2),
            ),
            ('Year high', Fmt.money(a.yearHigh), Fmt.money(b.yearHigh)),
            ('Year low', Fmt.money(a.yearLow), Fmt.money(b.yearLow)),
            ('Sector', a.sector, b.sector),
          ])
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: context.colors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(left, style: context.text.titleSmall)),
                  Expanded(child: Center(child: Caption(label))),
                  Expanded(
                    child: Text(
                      right,
                      textAlign: TextAlign.end,
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
