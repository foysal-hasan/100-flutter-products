import 'package:vaultbank/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/account.dart';
import '../../domain/statement.dart';
import '../bank_context.dart';
import '../widgets/transaction_tile.dart';
import 'move_page.dart';
import 'send_page.dart';
import 'statement_page.dart';

/// Balance history, details and activity of one account.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.accountId});

  final String accountId;

  Future<void> _rename(BuildContext context, Account account) async {
    final cubit = context.read<CollectionCubit<Account>>();
    final name = await context.sheet<String>(
      (_) => _RenameSheet(initial: account.name),
    );
    if (name != null) await cubit.update(account.copyWith(name: name));
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final prefs = context.watchPreferences();
    final account = bank.account(accountId);
    if (account == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.account_balance_outlined,
          title: 'Account not found',
        ),
      );
    }
    final now = DateTime.now();
    final history = bank.transactions
        .where((t) => t.accountId == accountId)
        .toList();
    final statement = Statement(
      account: account,
      month: DateTime(now.year, now.month),
      transactions: history,
    );
    final curve = [
      for (var week = 12; week > 0; week--)
        account.balance -
            history
                .where(
                  (t) => t.date.isAfter(now.subtract(Duration(days: week * 7))),
                )
                .fold<double>(0, (s, t) => s + t.amount),
      account.balance,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          IconButton(
            tooltip: 'Rename account',
            onPressed: () => _rename(context, account),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Available',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(
            prefs.balance(account.balance),
            style: context.text.displaySmall,
          ),
          Row(
            children: [
              Text('Account ${account.number}'),
              IconButton(
                tooltip: 'Copy account number',
                visualDensity: VisualDensity.compact,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: account.number));
                  if (context.mounted) context.toast('Account number copied');
                },
                icon: const Icon(Icons.copy_rounded, size: 17),
              ),
            ],
          ),
          if (!prefs.hideBalances) ...[
            const SizedBox(height: Gap.sm),
            LineChart(
              values: curve,
              height: 110,
              color: context.colors.tertiary,
              labels: const ['12 weeks ago', '6 weeks', 'Now'],
            ),
          ],
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      context.push<void>(SendPage(fromId: accountId)),
                  child: const Text('Send'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push<void>(MovePage(fromId: accountId)),
                  child: const Text('Move'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'In this month',
                  value: Fmt.money(statement.moneyIn),
                  color: const Color(0xFF1F9D61),
                  icon: Icons.south_west_rounded,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Out this month',
                  value: Fmt.money(statement.moneyOut),
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          AppCard(
            onTap: () =>
                context.push<void>(StatementPage(accountId: accountId)),
            child: const Row(
              children: [
                Icon(Icons.description_outlined),
                SizedBox(width: Gap.md),
                Expanded(child: Text('Statements')),
                Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SectionHeader('Activity'),
          if (history.isEmpty) const Text('No transactions yet.'),
          for (final t in history.take(20)) TransactionTile(t),
        ],
      ),
    );
  }
}

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.initial});

  final String initial;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Rename account', style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 24,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) context.pop(_name.text.trim());
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
