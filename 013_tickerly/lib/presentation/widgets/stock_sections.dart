import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../pages/orders_page.dart';
import 'change_text.dart';
import 'story_tile.dart';

/// Everything below the chart: position, key figures, dividends and news.
class StockDetails extends StatelessWidget {
  const StockDetails({super.key, required this.stock});

  final Stock stock;

  @override
  Widget build(BuildContext context) {
    final position = context.watchPortfolio().positionOf(stock.id);
    final orders = context
        .watchOrders()
        .where((o) => o.symbol == stock.id)
        .toList();
    final today = stock.candles.last;
    final news = context.watch<CollectionCubit<NewsStory>>().items.where(
      (n) => n.symbols.contains(stock.id),
    );
    final next = [...stock.dividends]
      ..sort((a, b) => b.exDate.compareTo(a.exDate));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (position != null) ...[
          const SectionHeader('Your position'),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: '${position.shares} shares',
                  value: Fmt.money(position.shares * stock.price),
                  caption: 'Bought at ${Fmt.money(position.averageCost)}',
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Unrealised',
                  value: signedMoney(position.profitAt(stock.price)),
                  caption: signedPercent(position.returnAt(stock.price)),
                  color: changeColor(context, position.profitAt(stock.price)),
                ),
              ),
            ],
          ),
        ],
        const SectionHeader('Key figures', padding: EdgeInsets.only(top: 24)),
        _RangeBar(
          label: 'Today',
          low: today.low,
          high: today.high,
          value: stock.price,
        ),
        _RangeBar(
          label: '52 weeks',
          low: stock.yearLow,
          high: stock.yearHigh,
          value: stock.price,
        ),
        DataRowTile('Market value', '\$${Fmt.compact(stock.marketCap)}'),
        DataRowTile('Average volume', Fmt.compact(stock.averageVolume)),
        DataRowTile(
          'Price to earnings',
          stock.peRatio == null
              ? 'No profit yet'
              : stock.peRatio!.toStringAsFixed(1),
        ),
        DataRowTile(
          'Dividend yield',
          stock.dividendYield == 0
              ? 'None'
              : Fmt.percent(stock.dividendYield, decimals: 2),
        ),
        if (next.isNotEmpty)
          DataRowTile(
            'Last dividend',
            '${Fmt.money(next.first.amount)} on '
                '${Fmt.dayMonth(next.first.exDate)}',
          ),
        DataRowTile('Sector', stock.sector),
        if (orders.isNotEmpty)
          DataRowTile(
            'Your orders',
            '${orders.length}',
            onTap: () => context.push<void>(OrdersPage(symbol: stock.id)),
          ),
        const SectionHeader('About'),
        Text(stock.about, style: context.text.bodyMedium),
        if (news.isNotEmpty) ...[
          const SectionHeader('News', padding: EdgeInsets.only(top: 24)),
          for (final story in news) StoryTile(story),
        ],
      ],
    );
  }
}

/// Position of the price between a low and a high.
class _RangeBar extends StatelessWidget {
  const _RangeBar({
    required this.label,
    required this.low,
    required this.high,
    required this.value,
  });

  final String label;
  final double low;
  final double high;
  final double value;

  @override
  Widget build(BuildContext context) {
    final ratio = high == low
        ? 0.5
        : ((value - low) / (high - low)).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Caption(Fmt.money(low)),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium,
                ),
              ),
              Caption(Fmt.money(high)),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 12,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: [
                        changeColor(context, -1).withValues(alpha: 0.6),
                        changeColor(context, 1).withValues(alpha: 0.6),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment(ratio * 2 - 1, 0),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.onSurface,
                      border: Border.all(
                        width: 2,
                        color: context.colors.surface,
                      ),
                    ),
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
