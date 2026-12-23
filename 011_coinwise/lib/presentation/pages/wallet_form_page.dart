import 'package:coinwise/core/core.dart';

import '../../domain/wallet.dart';
import '../books_context.dart';
import '../widgets/form_fields.dart';

/// Creates an account, or edits [wallet].
class WalletFormPage extends StatefulWidget {
  const WalletFormPage({super.key, this.wallet});

  final Wallet? wallet;

  @override
  State<WalletFormPage> createState() => _WalletFormPageState();
}

class _WalletFormPageState extends State<WalletFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.wallet?.name);
  late final _opening = TextEditingController(
    text: AmountField.textOf(widget.wallet?.openingBalance ?? 0),
  );
  late final _limit = TextEditingController(
    text: AmountField.textOf(widget.wallet?.creditLimit),
  );
  late WalletType _type = widget.wallet?.type ?? WalletType.checking;

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Wallet>>();
    final wallet = Wallet(
      id: widget.wallet?.id ?? newId(),
      name: _name.text.trim(),
      type: _type,
      openingBalance: AmountField.parse(_opening.text),
      creditLimit: _type == WalletType.credit
          ? AmountField.parse(_limit.text)
          : 0,
      isArchived: widget.wallet?.isArchived ?? false,
    );
    final saved = await (widget.wallet == null
        ? cubit.add(wallet)
        : cubit.update(wallet));
    if (saved && mounted) context.pop<void>();
  }

  /// Accounts with history can only be archived, so past reports stay correct.
  Future<void> _remove({required bool inUse}) async {
    final cubit = context.read<CollectionCubit<Wallet>>();
    final wallet = widget.wallet!;
    final done = inUse
        ? await cubit.update(wallet.copyWith(isArchived: !wallet.isArchived))
        : await cubit.remove(wallet.id);
    if (!done || !mounted) return;
    final what = !inUse
        ? 'deleted'
        : wallet.isArchived
        ? 'restored'
        : 'archived';
    context
      ..undoable(
        '${wallet.name} $what',
        () => inUse ? cubit.update(wallet) : cubit.add(wallet),
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = widget.wallet;
    final inUse = wallet != null && context.watchBooks().walletInUse(wallet.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(wallet == null ? 'New account' : 'Edit account'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Wrap(
              spacing: Gap.sm,
              children: [
                for (final t in WalletType.values)
                  ChoiceChip(
                    label: Text(
                      t.label,
                      style: TextStyle(
                        color: t == _type
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: t == _type,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              key: const ValueKey('name'),
              controller: _name,
              maxLength: 30,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Account name'),
            ),
            AmountField(
              controller: _opening,
              label: 'Opening balance',
              min: -1000000,
            ),
            const SizedBox(height: 6),
            Text(
              _type == WalletType.credit
                  ? 'Enter what you owed as a negative number.'
                  : 'The balance before your first entry.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (_type == WalletType.credit) ...[
              const SizedBox(height: Gap.lg),
              TextFormField(
                controller: _limit,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validators.number(min: 1, max: 1000000),
                decoration: InputDecoration(
                  labelText: 'Credit limit',
                  prefixText: '${context.watchPreferences().currency.symbol} ',
                ),
              ),
            ],
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Save account')),
            if (wallet != null) ...[
              const SizedBox(height: Gap.sm),
              TextButton(
                onPressed: () => _remove(inUse: inUse),
                child: Text(
                  !inUse
                      ? 'Delete account'
                      : wallet.isArchived
                      ? 'Restore account'
                      : 'Archive account',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
