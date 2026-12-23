import 'package:satoshi_view/core/core.dart';

import '../../domain/ledger.dart';
import '../../domain/transaction.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/tx_tile.dart';
import 'coin_page.dart';
import 'tx_form_page.dart';
import 'wallets_page.dart';

/// One transaction with its result and the lots it used.
class TxPage extends StatelessWidget {
  const TxPage({super.key, required this.txId});

  final String txId;

  Future<void> _delete(BuildContext context, CoinTx tx) async {
    final cubit = context.read<CollectionCubit<CoinTx>>();
    final problem = ledgerProblem(cubit.items.where((t) => t.id != tx.id));
    if (problem != null) {
      context.toast(problem);
      return;
    }
    if (!await cubit.remove(tx.id) || !context.mounted) return;
    context
      ..undoable('Transaction deleted', () => cubit.add(tx))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final tx = context
        .watchTransactions()
        .where((t) => t.id == txId)
        .firstOrNull;
    if (tx == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'This transaction was deleted',
        ),
      );
    }
    final market = context.watchMarket();
    final money = market.money;
    final coin = market.coin(tx.coinId);
    final wallets = context.watchWallets();
    String walletName(String? id) =>
        wallets.where((w) => w.id == id).firstOrNull?.name ?? 'Deleted wallet';
    final price = market.price(tx.coinId);
    final lots = context
        .watchLedger()
        .disposals
        .where((d) => d.txId == tx.id)
        .toList();
    final gain = lots.fold<double>(0, (s, d) => s + d.gain);
    final since = tx.price <= 0 ? 0.0 : price / tx.price - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(tx.type.label),
        actions: [
          IconButton(
            tooltip: 'Edit transaction',
            onPressed: () => context.push<void>(TxFormPage(tx: tx)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete transaction',
            onPressed: () => _delete(context, tx),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(child: CoinBadge(coin, size: 72)),
          const SizedBox(height: Gap.md),
          Text(
            coinAmount(tx.amount, tx.coinId),
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: 4),
          Center(
            child: Pill(
              '${tx.type.past} ${Fmt.date(tx.date)}',
              icon: tx.type.icon,
              color: tx.type.color(context),
            ),
          ),
          const SizedBox(height: Gap.xl),
          InfoCard(
            rows: [
              InfoRow('Value then', money.value(tx.value)),
              InfoRow('Price then', money.price(tx.price)),
              if (tx.fee > 0) InfoRow('Trading fee', money.value(tx.fee)),
              if (tx.networkFee > 0)
                InfoRow('Network fee', coinAmount(tx.networkFee, tx.coinId)),
              InfoRow(
                tx.type == TxType.transfer ? 'From' : 'Wallet',
                walletName(tx.walletId),
                onTap: () =>
                    context.push<void>(WalletPage(walletId: tx.walletId)),
              ),
              if (tx.toWalletId != null)
                InfoRow(
                  'To',
                  walletName(tx.toWalletId),
                  onTap: () =>
                      context.push<void>(WalletPage(walletId: tx.toWalletId!)),
                ),
              InfoRow(
                'Coin',
                coin?.name ?? tx.coinId,
                onTap: () => context.push<void>(CoinPage(coinId: tx.coinId)),
              ),
            ],
          ),
          if (tx.type != TxType.transfer) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Row(
                children: [
                  Icon(
                    since < 0
                        ? Icons.trending_down_rounded
                        : Icons.trending_up_rounded,
                    color: trendColor(context, since),
                  ),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(
                      'Worth ${money.value(tx.amount * price)} today, '
                      '${signedPercent(since)} since then.',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (tx.note.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            AppCard(child: Text(tx.note, style: context.text.bodyMedium)),
          ],
          if (lots.isNotEmpty) ...[
            const SectionHeader('Realised result'),
            InfoCard(
              rows: [
                InfoRow(
                  'Gain',
                  money.signed(gain),
                  color: trendColor(context, gain),
                ),
                for (final d in lots)
                  InfoRow(
                    'Bought ${Fmt.date(d.acquired)}',
                    '${coinAmount(d.amount, d.coinId)}, '
                        '${d.isLongTerm ? 'long' : 'short'} term',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
