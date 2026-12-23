import 'package:coinwise/core/core.dart';

import '../../domain/entry.dart';
import '../../domain/wallet.dart';
import '../books_context.dart';
import '../widgets/entry_tile.dart';
import '../widgets/form_fields.dart';
import '../widgets/transfer_tile.dart';
import 'entry_form_page.dart';
import 'transfer_form_page.dart';
import 'wallet_form_page.dart';

/// Balance history and statement of one account.
class WalletPage extends StatelessWidget {
  const WalletPage({super.key, required this.walletId});

  final String walletId;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final wallet = books.wallet(walletId);
    if (wallet == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: 'This account was deleted',
        ),
      );
    }
    final now = DateTime.now();
    final statement = <(DateTime, Entity)>[
      for (final e in books.entries)
        if (e.walletId == walletId) (e.date, e),
      for (final t in books.transfers)
        if (t.effectOn(walletId) != 0) (t.date, t),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    final history = [
      for (var week = 12; week > 0; week--)
        books.balance(wallet, asOf: now.subtract(Duration(days: week * 7))),
      books.balance(wallet),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(wallet.name),
        actions: [
          IconButton(
            tooltip: 'Edit account',
            onPressed: () => context.push<void>(WalletFormPage(wallet: wallet)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: statement.length.clamp(1, 120) + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      wallet.iconData,
                      size: 18,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      wallet.isArchived
                          ? '${wallet.type.label}, archived'
                          : wallet.type.label,
                    ),
                  ],
                ),
                Text(
                  prefs.money(history.last),
                  style: context.text.displaySmall,
                ),
                const SizedBox(height: Gap.md),
                LineChart(
                  values: history,
                  height: 120,
                  labels: const ['12 weeks ago', '6 weeks ago', 'Now'],
                ),
                const SizedBox(height: Gap.lg),
                Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: wallet.isArchived
                            ? null
                            : () => context.push<void>(
                                TransferFormPage(
                                  fromId: wallet.isCredit ? null : walletId,
                                  toId: wallet.isCredit ? walletId : null,
                                ),
                              ),
                        child: Text(wallet.isCredit ? 'Pay card' : 'Transfer'),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: wallet.isArchived
                            ? null
                            : () => context.push<void>(
                                EntryFormPage(walletId: walletId),
                              ),
                        child: const Text('Add entry'),
                      ),
                    ),
                  ],
                ),
                const SectionHeader('Statement'),
              ],
            );
          }
          if (statement.isEmpty) {
            return const Text('No movements yet.');
          }
          return switch (statement[index - 1].$2) {
            final Transfer t => TransferTile(
              transfer: t,
              walletId: walletId,
              otherName: books.walletName(
                t.fromId == walletId ? t.toId : t.fromId,
              ),
            ),
            final Entry e => EntryTile(
              e,
              books: books,
              detail:
                  '${books.category(e.categoryId).name} · '
                  '${Fmt.dayMonth(e.date)}',
            ),
            _ => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}
