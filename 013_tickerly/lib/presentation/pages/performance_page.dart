import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/performance.dart';
import '../../domain/portfolio.dart';
import '../market_context.dart';
import '../widgets/range_selector.dart';
import '../widgets/change_text.dart';
import '../widgets/comparison_chart.dart';
import 'order_page.dart';

/// The account against the market, and how good the closed trades were.
class PerformancePage extends StatefulWidget {
  const PerformancePage({super.key});

  @override
  State<PerformancePage> createState() => _PerformancePageState();
}

class _PerformancePageState extends State<PerformancePage> {
  ChartRange _range = ChartRange.half;

  @override
  Widget build(BuildContext context) {
    final portfolio = context.watchPortfolio();
    final market = context.watchMarket();
    final stocks = market.values.toList();
    final curve = equityCurve(
      orders: context.watchOrders(),
      stocks: stocks,
      startingCash: portfolio.startingCash,
      range: _range,
    );
    final index = marketIndex(stocks, _range);
    final own = changeOver(curve);
    final benchmark = changeOver(index);
    final stats = TradeStats(portfolio.trades);
    final unrealised = portfolio.positions.fold<double>(
      0,
      (s, p) => s + p.profitAt(market[p.symbol]?.price ?? p.averageCost),
    );
    const marketColor = Color(0xFFE5A83B);
    return Scaffold(
      appBar: AppBar(title: const Text('Performance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            children: [
              for (final (label, value, color) in [
                ('You', own, context.colors.primary),
                ('Market', benchmark, marketColor),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(radius: 5, backgroundColor: color),
                          const SizedBox(width: 8),
                          Text(label, style: context.text.bodyMedium),
                        ],
                      ),
                      ChangeText(value, style: context.text.headlineSmall),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          ComparisonChart(
            series: [
              (values: index, color: marketColor),
              (values: curve, color: context.colors.primary),
            ],
          ),
          const SizedBox(height: Gap.md),
          RangeSelector(
            selected: _range,
            onSelected: (range) => setState(() => _range = range),
          ),
          const SectionHeader('Where the result comes from'),
          for (final (label, value) in [
            ('Open positions', unrealised),
            ('Closed trades', portfolio.realisedProfit),
            ('Dividends', portfolio.dividendIncome),
          ])
            DataRowTile(
              label,
              signedMoney(value),
              color: changeColor(context, value),
            ),
          DataRowTile(
            'Deepest fall',
            Fmt.percent(maxDrawdown(curve), decimals: 1),
          ),
          const SectionHeader('Closed trades'),
          if (stats.trades.isEmpty)
            const Caption(
              'Sell a position to see how your decisions worked out.',
              maxLines: 2,
            )
          else ...[
            _TradeQuality(stats),
            const SizedBox(height: Gap.sm),
            for (final t in stats.trades.reversed) _TradeRow(t),
          ],
        ],
      ),
    );
  }
}

class _TradeQuality extends StatelessWidget {
  const _TradeQuality(this.stats);

  final TradeStats stats;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Gap.sm,
    children: [
      Expanded(
        child: StatTile(
          label: 'Win rate',
          value: Fmt.percent(stats.winRate),
          color: context.colors.primary,
        ),
      ),
      Expanded(
        child: StatTile(
          label: 'Average win',
          value: Fmt.money(stats.averageWin),
        ),
      ),
      Expanded(
        child: StatTile(
          label: 'Average loss',
          value: Fmt.money(stats.averageLoss.abs()),
        ),
      ),
    ],
  );
}

class _TradeRow extends StatelessWidget {
  const _TradeRow(this.trade);

  final ClosedTrade trade;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(OrderPage(orderId: trade.order.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          TickerBadge(trade.order.symbol),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${trade.order.shares} ${trade.order.symbol}',
                  style: context.text.titleSmall,
                ),
                Caption(
                  'Held ${trade.daysHeld} days · '
                  '${Fmt.date(trade.order.closedAt!)}',
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                signedMoney(trade.profit),
                style: context.text.titleSmall?.copyWith(
                  color: changeColor(context, trade.profit),
                ),
              ),
              ChangeText(trade.returnRate),
            ],
          ),
        ],
      ),
    ),
  );
}
