import 'package:vaultbank/core/core.dart';

import '../../domain/bank.dart';
import '../../domain/transaction.dart';
import '../bank_context.dart';
import '../widgets/fields.dart';
import '../widgets/note_sheet.dart';
import '../widgets/transaction_tile.dart';
import 'account_page.dart';
import 'card_page.dart';
import 'dispute_page.dart';
import 'payee_page.dart';
import 'send_page.dart';
import 'vault_page.dart';

/// Details of one transaction, with links to everything it touches.
class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final t = bank.transaction(transactionId);
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction')),
      body: t == null
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Transaction not found',
            )
          : _TransactionBody(transaction: t, bank: bank),
    );
  }
}

class _TransactionBody extends StatelessWidget {
  const _TransactionBody({required this.transaction, required this.bank});

  final BankTransaction transaction;
  final Bank bank;

  Future<void> _update(BuildContext context, BankTransaction next) =>
      context.read<CollectionCubit<BankTransaction>>().update(next);

  Future<void> _pickCategory(BuildContext context) async {
    final category = await context.sheet<String>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Category', style: context.text.titleLarge),
          const SizedBox(height: Gap.sm),
          for (final c in spendingCategories)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CategoryBadge(c, size: 38),
              title: Text(c),
              trailing: c == transaction.category
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => context.pop(c),
            ),
        ],
      ),
    );
    if (category != null && context.mounted) {
      await _update(context, transaction.copyWith(category: category));
    }
  }

  Future<void> _editNote(BuildContext context) async {
    final note = await context.sheet<String>(
      (_) => NoteSheet(initial: transaction.note),
    );
    if (note != null && context.mounted) {
      await _update(context, transaction.copyWith(note: note));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final now = DateTime.now();
    final account = bank.account(t.accountId);
    final card = bank.card(t.cardId);
    final payee = bank.payee(t.payeeId);
    final vault = bank.vaults.where((v) => v.id == t.vaultId).firstOrNull;
    final disputes = bank.disputes.where((d) => d.transactionId == t.id);
    final isOpen = disputes.any((d) => !d.isClosed);
    final canDispute = Dispute.problemWith(t, bank.disputes, now) == null;
    final others = bank.transactions
        .where((o) => o.title == t.title && o.id != t.id)
        .take(3);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Center(
          child: t.payeeId != null
              ? Avatar(t.title, size: 68)
              : CategoryBadge(t.category, size: 68),
        ),
        const SizedBox(height: Gap.md),
        Text(
          signedMoney(t.amount),
          textAlign: TextAlign.center,
          style: context.text.displaySmall?.copyWith(
            color: t.isOutgoing ? null : const Color(0xFF1F9D61),
          ),
        ),
        Text(
          t.title,
          textAlign: TextAlign.center,
          style: context.text.titleMedium,
        ),
        if (isOpen)
          const Padding(
            padding: EdgeInsets.only(top: Gap.sm),
            child: Center(
              child: Pill('Problem reported', icon: Icons.flag_outlined),
            ),
          ),
        const SizedBox(height: Gap.xl),
        DetailCard(
          rows: [
            DetailRow('Date', '${Fmt.date(t.date)}, ${Fmt.time(t.date)}'),
            DetailRow(
              'Category',
              t.category,
              onTap: spendingCategories.contains(t.category)
                  ? () => _pickCategory(context)
                  : null,
            ),
            DetailRow(
              'Account',
              account?.name ?? 'Closed account',
              onTap: account == null
                  ? null
                  : () =>
                        context.push<void>(AccountPage(accountId: account.id)),
            ),
            if (card != null)
              DetailRow(
                'Card',
                '${card.label} ·· ${card.last4}',
                onTap: () => context.push<void>(CardPage(cardId: card.id)),
              ),
            if (payee != null)
              DetailRow(
                'Payee',
                payee.masked,
                onTap: () => context.push<void>(PayeePage(payeeId: payee.id)),
              ),
            if (vault != null)
              DetailRow(
                'Vault',
                vault.name,
                onTap: () => context.push<void>(VaultPage(vaultId: vault.id)),
              ),
            DetailRow(
              'Note',
              t.note.isEmpty ? 'Add a note' : t.note,
              onTap: () => _editNote(context),
            ),
            DetailRow('Reference', t.reference),
          ],
        ),
        const SizedBox(height: Gap.lg),
        if (payee != null)
          FilledButton(
            onPressed: () => context.push<void>(
              SendPage(payeeId: payee.id, amount: -t.amount, note: t.note),
            ),
            child: const Text('Pay again'),
          ),
        if (canDispute || disputes.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () =>
                context.push<void>(DisputePage(transactionId: t.id)),
            icon: const Icon(Icons.flag_outlined, size: 20),
            label: Text(
              canDispute ? 'Report a problem' : 'View reported problem',
            ),
          ),
        if (others.isNotEmpty) ...[
          SectionHeader('More from ${t.title}'),
          for (final o in others) TransactionTile(o, detail: Fmt.date(o.date)),
        ],
      ],
    );
  }
}
