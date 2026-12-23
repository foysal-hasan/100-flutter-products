import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../bank_context.dart';
import '../cubits/payments_cubit.dart';
import 'fields.dart';

/// Adds money to a vault or takes it out.
class VaultMoveSheet extends StatefulWidget {
  const VaultMoveSheet({
    super.key,
    required this.vault,
    required this.isDeposit,
  });

  final Vault vault;
  final bool isDeposit;

  @override
  State<VaultMoveSheet> createState() => _VaultMoveSheetState();
}

class _VaultMoveSheetState extends State<VaultMoveSheet> {
  final _amount = TextEditingController();
  String? _accountId;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit(String accountId) async {
    final amount = AmountInput.parse(_amount.text) ?? 0;
    if (amount <= 0) {
      setState(() => _error = 'Enter an amount above zero');
      return;
    }
    final problem = await context.read<PaymentsCubit>().moveToVault(
      vaultId: widget.vault.id,
      accountId: accountId,
      amount: widget.isDeposit ? amount : -amount,
    );
    if (!mounted) return;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watchBank().accounts;
    final account = accounts.firstWhere(
      (a) => a.id == _accountId,
      orElse: () => accounts.first,
    );
    final missing = widget.vault.target - widget.vault.saved;
    final shortcuts = widget.isDeposit
        ? [25.0, 50.0, 100.0, if (missing > 0) missing]
        : [if (widget.vault.saved > 50) 50.0, widget.vault.saved];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.isDeposit
              ? 'Add to ${widget.vault.name}'
              : 'Take out of ${widget.vault.name}',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        AmountInput(controller: _amount, errorText: _error),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          children: [
            for (final value in shortcuts)
              ActionChip(
                label: Text(
                  value == missing || value == widget.vault.saved
                      ? 'All ${Fmt.money(value)}'
                      : Fmt.money(value, decimals: 0),
                ),
                onPressed: () => _amount.text = value.toStringAsFixed(2),
              ),
          ],
        ),
        const SizedBox(height: Gap.md),
        AccountPicker(
          label: widget.isDeposit ? 'From' : 'To',
          accounts: accounts,
          selected: account,
          onSelected: (id) => setState(() => _accountId = id),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: () => _submit(account.id),
          child: Text(widget.isDeposit ? 'Add money' : 'Withdraw'),
        ),
      ],
    );
  }
}
