import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';
import '../../domain/order.dart';
import '../market_context.dart';
import 'change_text.dart';

/// Last look at an order. Pops true to send it.
class TicketSummary extends StatelessWidget {
  const TicketSummary({
    super.key,
    required this.stock,
    required this.side,
    required this.type,
    required this.shares,
    required this.triggerPrice,
    required this.dayOnly,
  });

  final Stock stock;
  final OrderSide side;
  final OrderType type;
  final int shares;
  final double? triggerPrice;
  final bool dayOnly;

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final price = market[stock.id]?.price ?? stock.price;
    final portfolio = context.watchPortfolio();
    final cost = shares * (triggerPrice ?? price);
    final value = portfolio.valueWith((id) => market[id]?.price ?? 0);
    final held = portfolio.sharesOf(stock.id) * price;
    final share = value <= 0 ? 0.0 : (held + cost) / value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${side.label} $shares ${stock.id}',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: Gap.sm),
        DataRowTile('Order type', type.label),
        DataRowTile(
          triggerPrice == null ? 'Price, about' : '${type.label} price',
          Fmt.money(triggerPrice ?? price),
        ),
        DataRowTile(
          side == OrderSide.buy ? 'Total cost' : 'You receive',
          Fmt.money(cost),
        ),
        if (triggerPrice != null)
          DataRowTile('Valid', dayOnly ? 'Today only' : 'Until cancelled'),
        if (side == OrderSide.buy && share > 0.3)
          Padding(
            padding: const EdgeInsets.only(top: Gap.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: Color(0xFFE5A83B),
                ),
                const SizedBox(width: Gap.sm),
                Expanded(
                  child: Text(
                    '${stock.id} would make up ${Fmt.percent(share)} of your '
                    'account. One bad day would hurt.',
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: () => context.pop(true),
          child: const Text('Send order'),
        ),
        TextButton(
          onPressed: () => context.pop(false),
          child: const Text('Change something'),
        ),
      ],
    );
  }
}
