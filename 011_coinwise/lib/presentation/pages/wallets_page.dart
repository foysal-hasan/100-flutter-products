import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry.dart';
import '../../domain/wallet.dart';
import '../books_context.dart';
import '../widgets/form_fields.dart';
import '../widgets/period_switcher.dart';
import 'transfer_form_page.dart';
import 'wallet_form_page.dart';
import 'wallet_page.dart';

class WalletsPage extends StatelessWidget {
  const WalletsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Accounts'),
      actions: [
        IconButton(
          tooltip: 'New account',
          onPressed: () => context.push<void>(const WalletFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Entry>(
      builder: (context, _) => _WalletsBody(context.watchBooks()),
    ),
  );
}

class _WalletsBody extends StatelessWidget {
  const _WalletsBody(this.books);

  final Books books;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final periods = prefs.periodOf(DateTime.now()).trailing(6);
    final history = [
      for (final p in periods) books.netWorth(asOf: p.start),
      books.netWorth(),
    ];
    final change = history.last - history[history.length - 2];
    final active = books.activeWallets;
    final archived = books.wallets.where((w) => w.isArchived).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        Text(
          'Net worth',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Text(prefs.money(history.last), style: context.text.displaySmall),
        Text(
          '${prefs.signed(change)} this month',
          style: context.text.labelLarge?.copyWith(
            color: change < 0 ? context.colors.error : context.colors.primary,
          ),
        ),
        const SizedBox(height: Gap.md),
        LineChart(
          values: history,
          height: 110,
          labels: [for (final p in periods) p.shortLabel, 'Now'],
        ),
        const SizedBox(height: Gap.lg),
        for (final w in active)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: _WalletCard(wallet: w, balance: books.balance(w)),
          ),
        const SizedBox(height: Gap.xs),
        OutlinedButton.icon(
          onPressed: active.length < 2
              ? null
              : () => context.push<void>(const TransferFormPage()),
          icon: const Icon(Icons.swap_horiz_rounded),
          label: const Text('Move money between accounts'),
        ),
        if (archived.isNotEmpty) ...[
          const SectionHeader('Archived'),
          for (final w in archived)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: _WalletCard(wallet: w, balance: books.balance(w)),
            ),
        ],
      ],
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.wallet, required this.balance});

  final Wallet wallet;
  final double balance;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final owed = balance < 0 ? -balance : 0.0;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      onTap: () => context.push<void>(WalletPage(walletId: wallet.id)),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: context.colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  wallet.iconData,
                  size: 22,
                  color: context.colors.primary,
                ),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(wallet.type.label, style: muted),
                  ],
                ),
              ),
              Text(prefs.money(balance), style: context.text.titleMedium),
            ],
          ),
          if (wallet.isCredit && wallet.creditLimit > 0) ...[
            const SizedBox(height: Gap.md),
            LinearProgressIndicator(
              value: (owed / wallet.creditLimit).clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              color: context.colors.tertiary,
              backgroundColor: context.colors.tertiary.withValues(alpha: 0.16),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${Fmt.percent(owed / wallet.creditLimit)} of limit used',
                    style: muted,
                  ),
                ),
                Text(
                  '${prefs.money(wallet.creditLimit - owed, whole: true)} left',
                  style: muted,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
