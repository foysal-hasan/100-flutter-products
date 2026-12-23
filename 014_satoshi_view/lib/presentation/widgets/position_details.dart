import 'package:satoshi_view/core/core.dart';

import '../../domain/ledger.dart';
import '../portfolio_context.dart';
import 'common.dart';

/// Value, cost, wallets and tax lots of one position.
class PositionDetails extends StatelessWidget {
  const PositionDetails({
    super.key,
    required this.position,
    required this.market,
  });

  final Position position;
  final Market market;

  @override
  Widget build(BuildContext context) {
    final price = market.price(position.coinId);
    final ledger = context.watchLedger();
    final isHidden = context.watchPreferences().hideValues;
    String money(double usd) => isHidden ? '••••' : market.money.value(usd);
    return Column(
      children: [
        InfoCard(
          rows: [
            InfoRow('Value', money(position.valueAt(price))),
            InfoRow(
              'Amount',
              isHidden ? '••••' : coinAmount(position.amount, position.coinId),
            ),
            InfoRow('Average cost', market.money.price(position.averageCost)),
            InfoRow(
              'Unrealised',
              '${isHidden ? '' : '${market.money.signed(position.profitAt(price))} '}'
                  '(${signedPercent(position.returnAt(price))})',
              color: trendColor(context, position.profitAt(price)),
            ),
            for (final w in context.watchWallets())
              if (ledger.balance(w.id, position.coinId) case final amount
                  when amount > 0)
                InfoRow(
                  'In ${w.name}',
                  isHidden ? '••••' : coinAmount(amount, position.coinId),
                ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Card(
          child: ExpansionTile(
            shape: const Border(),
            title: Text(
              '${position.lots.length} purchase lots',
              style: context.text.titleSmall,
            ),
            subtitle: Muted('Sold in this order: ${ledger.method.label}'),
            children: [
              for (final lot in position.lots)
                InfoRow(
                  Fmt.date(lot.acquired),
                  '${isHidden ? '••••' : formatLot(lot)} at '
                  '${market.money.price(lot.unitCost)}',
                  color: trendColor(context, price - lot.unitCost),
                ),
              const SizedBox(height: Gap.sm),
            ],
          ),
        ),
      ],
    );
  }

  String formatLot(Lot lot) => coinAmount(lot.amount, position.coinId);
}
