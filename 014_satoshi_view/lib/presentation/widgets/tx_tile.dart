import 'package:satoshi_view/core/core.dart';

import '../../domain/transaction.dart';
import '../pages/tx_page.dart';
import '../portfolio_context.dart';
import 'common.dart';

extension TxStyle on TxType {
  IconData get icon => switch (this) {
    TxType.buy => Icons.south_west_rounded,
    TxType.sell => Icons.north_east_rounded,
    TxType.reward => Icons.auto_awesome_rounded,
    TxType.spend => Icons.shopping_bag_outlined,
    TxType.transfer => Icons.swap_horiz_rounded,
  };

  Color color(BuildContext context) => switch (this) {
    TxType.buy => trendColor(context, 1),
    TxType.sell => trendColor(context, -1),
    TxType.reward => context.colors.tertiary,
    TxType.spend => context.colors.primary,
    TxType.transfer => context.colors.onSurfaceVariant,
  };
}

class TxTile extends StatelessWidget {
  const TxTile(this.tx, {super.key});

  final CoinTx tx;

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final sign = switch (tx.type) {
      TxType.buy || TxType.reward => '+',
      TxType.sell || TxType.spend => '-',
      TxType.transfer => '',
    };
    return InkWell(
      onTap: () => context.push<void>(TxPage(txId: tx.id)),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CoinBadge(market.coin(tx.coinId)),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      tx.type.icon,
                      size: 14,
                      color: tx.type.color(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${tx.type.past} ${tx.coinId}',
                    style: context.text.titleSmall,
                  ),
                  Muted(
                    [
                      Fmt.date(tx.date),
                      if (tx.note.isNotEmpty) tx.note,
                    ].join(' · '),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  context.watchPreferences().hideValues
                      ? '••••'
                      : '$sign${coinAmount(tx.amount, tx.coinId)}',
                  style: context.text.titleSmall?.copyWith(
                    color: tx.type.isIncoming ? trendColor(context, 1) : null,
                  ),
                ),
                PrivateMoney(
                  tx.value,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
