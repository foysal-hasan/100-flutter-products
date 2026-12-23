import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/performance.dart';
import '../../domain/portfolio.dart';
import '../market_context.dart';
import '../widgets/range_selector.dart';
import '../widgets/change_text.dart';
import 'performance_page.dart';
import 'stock_page.dart';

enum _Sort {
  value('Value'),
  gain('Gain'),
  day('Today');

  const _Sort(this.label);

  final String label;
}

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  ChartRange _range = ChartRange.quarter;
  _Sort _sort = _Sort.value;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Portfolio'),
      actions: [
        IconButton(
          tooltip: 'Performance',
          onPressed: () => context.push<void>(const PerformancePage()),
          icon: const Icon(Icons.query_stats_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Stock>(
      builder: (context, _) {
        final portfolio = context.watchPortfolio();
        final market = context.watchMarket();
        final value = portfolio.valueWith((id) => market[id]?.price ?? 0);
        final curve = equityCurve(
          orders: context.watchOrders(),
          stocks: market.values.toList(),
          startingCash: portfolio.startingCash,
          range: _range,
        );
        final change = curve.isEmpty ? 0.0 : value - curve.first;
        final positions = [...portfolio.positions]
          ..sort((a, b) {
            double key(Position p) {
              final stock = market[p.symbol];
              if (stock == null) return 0;
              return switch (_sort) {
                _Sort.value => p.shares * stock.price,
                _Sort.gain => p.profitAt(stock.price),
                _Sort.day => stock.dayChange,
              };
            }

            return key(b).compareTo(key(a));
          });
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            const Caption('Account value'),
            FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(Fmt.money(value), style: context.text.displayMedium),
            ),
            Text(
              '${signedMoney(change)}  '
              '${signedPercent(curve.isEmpty ? 0 : change / curve.first)}  '
              '${_range.label}',
              style: context.text.titleSmall?.copyWith(
                color: changeColor(context, change),
              ),
            ),
            const SizedBox(height: Gap.md),
            LineChart(
              values: curve,
              height: 150,
              strokeWidth: 2,
              color: changeColor(context, change),
            ),
            const SizedBox(height: Gap.sm),
            RangeSelector(
              selected: _range,
              onSelected: (range) => setState(() => _range = range),
            ),
            const SizedBox(height: Gap.sm),
            DataRowTile('Cash', Fmt.money(portfolio.cash)),
            if (portfolio.reservedCash > 0)
              DataRowTile(
                'Held for open orders',
                Fmt.money(portfolio.reservedCash),
              ),
            DataRowTile('Buying power', Fmt.money(portfolio.buyingPower)),
            if (positions.isEmpty)
              EmptyState(
                icon: Icons.pie_chart_outline_rounded,
                title: 'All in cash',
                message: 'Buy your first stock with virtual money.',
                actionLabel: 'Discover stocks',
                onAction: () => AppShell.goTo(context, 1),
              )
            else ...[
              Row(
                children: [
                  const Expanded(child: SectionHeader('Positions')),
                  ChoiceChips<_Sort>(
                    values: _Sort.values,
                    labelOf: (s) => s.label,
                    selected: _sort,
                    onSelected: (s) => setState(() => _sort = s),
                  ),
                ],
              ),
              for (final p in positions)
                if (market[p.symbol] case final stock?)
                  _PositionRow(p, stock, share: p.shares * stock.price / value),
              const SectionHeader('Allocation'),
              _Allocation(portfolio: portfolio, market: market, value: value),
            ],
          ],
        );
      },
    ),
  );
}

class _PositionRow extends StatelessWidget {
  const _PositionRow(this.position, this.stock, {required this.share});

  final Position position;
  final Stock stock;
  final double share;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(StockPage(symbol: position.symbol)),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          TickerBadge(position.symbol),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(position.symbol, style: context.text.titleSmall),
                Caption(
                  '${position.shares} shares · ${Fmt.percent(share)} of account',
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(position.shares * stock.price),
                style: context.text.titleSmall,
              ),
              Text(
                '${signedMoney(position.profitAt(stock.price))} '
                '(${signedPercent(position.returnAt(stock.price))})',
                style: context.text.labelMedium?.copyWith(
                  color: changeColor(context, position.profitAt(stock.price)),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Allocation extends StatelessWidget {
  const _Allocation({
    required this.portfolio,
    required this.market,
    required this.value,
  });

  final Portfolio portfolio;
  final Map<String, Stock> market;
  final double value;

  @override
  Widget build(BuildContext context) {
    final sectors = sectorAllocation(portfolio, market);
    final points = [
      for (final (i, s) in sectors.indexed)
        ChartPoint(
          s.key,
          s.value,
          color: DonutChart.palette[i % DonutChart.palette.length],
        ),
      ChartPoint('Cash', portfolio.cash, color: context.colors.outline),
    ];
    return Row(
      children: [
        DonutChart(size: 132, thickness: 16, points: points),
        const SizedBox(width: Gap.xl),
        Expanded(
          child: Column(
            children: [
              for (final p in points)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: p.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          p.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium,
                        ),
                      ),
                      Text(
                        Fmt.percent(value <= 0 ? 0 : p.value / value),
                        style: context.text.labelLarge,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
