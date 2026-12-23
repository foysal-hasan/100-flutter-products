import 'package:satoshi_view/core/core.dart';

import '../../domain/transaction.dart';
import '../portfolio_context.dart';

/// Creates a wallet, or edits and deletes [wallet].
class WalletSheet extends StatefulWidget {
  const WalletSheet({super.key, this.wallet});

  final CoinWallet? wallet;

  @override
  State<WalletSheet> createState() => _WalletSheetState();
}

class _WalletSheetState extends State<WalletSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.wallet?.name);
  late WalletKind _kind = widget.wallet?.kind ?? WalletKind.exchange;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<CoinWallet>>();
    final wallet = CoinWallet(
      id: widget.wallet?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
    );
    final saved = await (widget.wallet == null
        ? cubit.add(wallet)
        : cubit.update(wallet));
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<CoinWallet>>();
    if (await cubit.remove(widget.wallet!.id) && mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = widget.wallet;
    final isUsed =
        wallet != null &&
        context.watchTransactions().any(
          (t) => t.walletId == wallet.id || t.toWalletId == wallet.id,
        );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            wallet == null ? 'New wallet' : 'Edit wallet',
            style: context.text.titleLarge,
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            key: const ValueKey('name'),
            controller: _name,
            maxLength: 24,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          ChoiceChips<WalletKind>(
            values: WalletKind.values,
            labelOf: (k) => k.label,
            selected: _kind,
            onSelected: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save wallet')),
          if (wallet != null)
            TextButton(
              onPressed: isUsed ? null : _delete,
              child: Text(
                isUsed
                    ? 'Wallets with history cannot be deleted'
                    : 'Delete wallet',
              ),
            ),
        ],
      ),
    );
  }
}
