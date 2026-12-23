import 'package:vaultbank/core/core.dart';

import '../bank_context.dart';
import '../cubits/payments_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/home_sections.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/vault_move_sheet.dart';
import 'vault_form_page.dart';

/// Progress of one savings vault, with deposits, withdrawals and round-ups.
class VaultPage extends StatelessWidget {
  const VaultPage({super.key, required this.vaultId});

  final String vaultId;

  Future<void> _sweep(BuildContext context, double amount) async {
    final accountId = context.readBank().accounts.first.id;
    final problem = await context.read<PaymentsCubit>().moveToVault(
      vaultId: vaultId,
      accountId: accountId,
      amount: amount,
      isRoundUp: true,
    );
    if (context.mounted) {
      context.toast(problem ?? '${Fmt.money(amount)} of round-ups moved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final prefs = context.watchPreferences();
    final vault = bank.vaults.where((v) => v.id == vaultId).firstOrNull;
    if (vault == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.lock_open_rounded,
          title: 'This vault was closed',
        ),
      );
    }
    final now = DateTime.now();
    final monthly = vault.monthlyNeeded(now);
    final roundUps = bank.roundUpsFor(vault);
    final history = bank.transactions
        .where((t) => t.vaultId == vaultId)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(vault.name),
        actions: [
          IconButton(
            tooltip: 'Edit vault',
            onPressed: () => context.push<void>(VaultFormPage(vault: vault)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: ProgressRing(
              value: vault.progress,
              size: 208,
              thickness: 16,
              color: context.colors.tertiary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    VaultIcons.of(vault.icon),
                    size: 28,
                    color: context.colors.tertiary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    prefs.balance(vault.saved),
                    style: context.text.headlineSmall,
                  ),
                  Text(
                    'of ${Fmt.money(vault.target, decimals: 0)}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: vault.saved <= 0
                      ? null
                      : () => context.sheet<void>(
                          (_) => VaultMoveSheet(vault: vault, isDeposit: false),
                        ),
                  child: const Text('Withdraw'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.sheet<void>(
                    (_) => VaultMoveSheet(vault: vault, isDeposit: true),
                  ),
                  child: const Text('Add money'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          DetailCard(
            rows: [
              if (vault.isReached)
                const DetailRow('Status', 'Target reached')
              else
                DetailRow(
                  'Still to save',
                  Fmt.money(vault.target - vault.saved),
                ),
              if (vault.deadline != null)
                DetailRow('Target date', Fmt.date(vault.deadline!)),
              if (monthly != null)
                DetailRow('Needed per month', Fmt.money(monthly)),
            ],
          ),
          if (vault.collectsRoundUps) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.toll_outlined, color: context.colors.tertiary),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${Fmt.money(roundUps)} in round-ups',
                          style: context.text.titleSmall,
                        ),
                        Text(
                          'From card purchases since '
                          '${Fmt.dayMonth(vault.roundUpsFrom!)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    onPressed: roundUps > 0
                        ? () => _sweep(context, roundUps)
                        : null,
                    child: const Text('Collect'),
                  ),
                ],
              ),
            ),
          ],
          const SectionHeader('History'),
          if (history.isEmpty)
            Text(
              'Deposits and withdrawals appear here.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final t in history)
            TransactionTile(
              t,
              fromVault: true,
              detail: [
                Fmt.dayMonth(t.date),
                if (t.note.isNotEmpty) t.note,
              ].join(' · '),
            ),
        ],
      ),
    );
  }
}
