import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../pages/stock_page.dart';
import 'change_text.dart';

/// Quote line: badge, name, sparkline and price.
class StockRow extends StatelessWidget {
  const StockRow(this.stock, {super.key, this.caption, this.trailing});

  final Stock stock;

  /// Replaces the company name.
  final String? caption;

  /// Replaces the change of the day.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final month = stock.closes(ChartRange.month);
    return InkWell(
      onTap: () => context.push<void>(StockPage(symbol: stock.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            TickerBadge(stock.id),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stock.id, style: context.text.titleSmall),
                  Caption(caption ?? stock.name),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            SizedBox(
              width: 58,
              child: LineChart(
                values: month,
                height: 30,
                fill: false,
                strokeWidth: 1.6,
                color: changeColor(context, changeOver(month)),
              ),
            ),
            SizedBox(
              width: 88,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Fmt.money(stock.price),
                    maxLines: 1,
                    style: context.text.titleSmall,
                  ),
                  trailing ?? ChangeText(stock.dayChange),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
