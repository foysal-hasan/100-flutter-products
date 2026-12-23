import 'package:satoshi_view/core/core.dart';

import '../../domain/transaction.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/tx_tile.dart';
import '../widgets/wallet_sheet.dart';
import 'coin_page.dart';
import 'tx_form_page.dart';

extension WalletStyle on WalletKind {
  IconData get icon => switch (this) {
    WalletKind.exchange => Icons.store_outlined,
    WalletKind.hot => Icons.smartphone_rounded,
    WalletKind.cold => Icons.ac_unit_rounded,
  };
}

/// Where the coins are, and how much of them sits on exchanges.
class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final ledger = context.watchLedger();
    final wallets = context.watchWallets();
    double valueOf(CoinWallet w) => ledger
        .balancesOf(w.id)
        .entries
        .fold(0, (s, e) => s + e.value * market.price(e.key));
    final total = wallets.fold<double>(0, (s, w) => s + valueOf(w));
    final atExchange = wallets
        .where((w) => w.kind == WalletKind.exchange)
        .fold<double>(0, (s, w) => s + valueOf(w));
    final share = total <= 0 ? 0.0 : atExchange / total;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallets'),
        actions: [
          IconButton(
            tooltip: 'New wallet',
            onPressed: () => context.sheet<void>((_) => const WalletSheet()),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: wallets.isEmpty
          ? EmptyState(
              icon: Icons.wallet_outlined,
              title: 'No wallets',
              message: 'Add the exchanges and devices that hold your coins.',
              actionLabel: 'Add a wallet',
              onAction: () => context.sheet<void>((_) => const WalletSheet()),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                if (total > 0)
                  AppCard(
                    child: Row(
                      children: [
                        ProgressRing(
                          value: 1 - share,
                          size: 64,
                          thickness: 8,
                          color: share > 0.5
                              ? context.colors.primary
                              : trendColor(context, 1),
                          child: Text(
                            Fmt.percent(1 - share),
                            style: context.text.labelMedium,
                          ),
                        ),
                        const SizedBox(width: Gap.lg),
                        Expanded(
                          child: Text(
                            share > 0.5
                                ? 'Most of your coins are on an exchange. '
                                      'Moving them to your own wallet lowers '
                                      'the risk.'
                                : 'In your own custody. Only '
                                      '${Fmt.percent(share)} sits on '
                                      'exchanges.',
                            style: context.text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: Gap.lg),
                for (final w in wallets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: AppCard(
                      onTap: () =>
                          context.push<void>(WalletPage(walletId: w.id)),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: context.colors.primary.withValues(
                              alpha: 0.16,
                            ),
                            child: Icon(
                              w.kind.icon,
                              size: 21,
                              color: context.colors.onSurface,
                            ),
                          ),
                          const SizedBox(width: Gap.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w.name, style: context.text.titleSmall),
                                Muted(
                                  '${w.kind.label} · '
                                  '${ledger.balancesOf(w.id).length} coins',
                                ),
                              ],
                            ),
                          ),
                          PrivateMoney(
                            valueOf(w),
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Balances and movements of one wallet.
class WalletPage extends StatelessWidget {
  const WalletPage({super.key, required this.walletId});

  final String walletId;

  @override
  Widget build(BuildContext context) {
    final wallet = context
        .watchWallets()
        .where((w) => w.id == walletId)
        .firstOrNull;
    if (wallet == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.wallet_outlined,
          title: 'This wallet was deleted',
        ),
      );
    }
    final market = context.watchMarket();
    final balances = context.watchLedger().balancesOf(walletId);
    final value = balances.entries.fold<double>(
      0,
      (s, e) => s + e.value * market.price(e.key),
    );
    final history =
        context
            .watchTransactions()
            .where((t) => t.walletId == walletId || t.toWalletId == walletId)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      appBar: AppBar(
        title: Text(wallet.name),
        actions: [
          IconButton(
            tooltip: 'Edit wallet',
            onPressed: () =>
                context.sheet<void>((_) => WalletSheet(wallet: wallet)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Muted(wallet.kind.label),
          PrivateMoney(value, style: context.text.displaySmall),
          const SizedBox(height: Gap.lg),
          OutlinedButton.icon(
            onPressed: balances.isEmpty
                ? null
                : () => context.push<void>(
                    TxFormPage(
                      walletId: walletId,
                      type: TxType.transfer,
                      coinId: balances.keys.first,
                    ),
                  ),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Record a transfer'),
          ),
          if (balances.isNotEmpty) ...[
            const SectionHeader('Balances'),
            for (final e in balances.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CoinBadge(market.coin(e.key)),
                title: Text(market.coin(e.key)?.name ?? e.key),
                subtitle: Muted(
                  context.watchPreferences().hideValues
                      ? '••••'
                      : coinAmount(e.value, e.key),
                ),
                trailing: PrivateMoney(
                  e.value * market.price(e.key),
                  style: context.text.titleSmall,
                ),
                onTap: () => context.push<void>(CoinPage(coinId: e.key)),
              ),
          ],
          const SectionHeader('History'),
          if (history.isEmpty) const Muted('Nothing moved here yet.'),
          for (final t in history) TxTile(t),
        ],
      ),
    );
  }
}
