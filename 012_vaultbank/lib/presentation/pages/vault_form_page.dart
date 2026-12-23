import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../bank_context.dart';
import '../cubits/payments_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/home_sections.dart';

/// Opens a savings vault, or edits [vault].
class VaultFormPage extends StatefulWidget {
  const VaultFormPage({super.key, this.vault});

  final Vault? vault;

  @override
  State<VaultFormPage> createState() => _VaultFormPageState();
}

class _VaultFormPageState extends State<VaultFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.vault?.name);
  late final _target = TextEditingController(
    text: widget.vault?.target.toStringAsFixed(2),
  );
  late String _icon = widget.vault?.icon ?? 'safe';
  late DateTime? _deadline = widget.vault?.deadline;
  late bool _roundUps = widget.vault?.collectsRoundUps ?? false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline != null && _deadline!.isAfter(now)
          ? _deadline!
          : DateTime(now.year, now.month + 6, now.day),
      firstDate: now,
      lastDate: DateTime(now.year + 15),
    );
    if (date != null && mounted) setState(() => _deadline = date);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Vault>>();
    final old = widget.vault;
    final vault = Vault(
      id: old?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      saved: old?.saved ?? 0,
      target: AmountInput.parse(_target.text)!,
      deadline: _deadline,
      roundUpsFrom: _roundUps ? old?.roundUpsFrom ?? DateTime.now() : null,
    );
    final saved = await (old == null ? cubit.add(vault) : cubit.update(vault));
    if (saved && mounted) context.pop<void>();
  }

  /// Closing pays the savings back first.
  Future<void> _close() async {
    final vault = widget.vault!;
    final vaults = context.read<CollectionCubit<Vault>>();
    final payments = context.read<PaymentsCubit>();
    final account = context.readBank().accounts.first;
    final confirmed = await context.confirm(
      title: 'Close ${vault.name}?',
      message: vault.saved > 0
          ? '${Fmt.money(vault.saved)} goes back to ${account.name}.'
          : 'The vault is empty.',
      action: 'Close vault',
    );
    if (!confirmed) return;
    if (vault.saved > 0) {
      final problem = await payments.moveToVault(
        vaultId: vault.id,
        accountId: account.id,
        amount: -vault.saved,
      );
      if (problem != null) {
        if (mounted) context.toast(problem);
        return;
      }
    }
    if (await vaults.remove(vault.id) && mounted) {
      context
        ..toast('${vault.name} closed')
        ..pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.vault == null ? 'New vault' : 'Edit vault'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final MapEntry(:key, value: icon) in VaultIcons.all.entries)
                Tooltip(
                  message: key,
                  child: Material(
                    color: key == _icon
                        ? context.colors.primary
                        : context.colors.surfaceContainerLow,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _icon = key),
                      child: SizedBox.square(
                        dimension: 50,
                        child: Icon(
                          icon,
                          size: 22,
                          color: key == _icon
                              ? context.colors.onPrimary
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          TextFormField(
            key: const ValueKey('name'),
            controller: _name,
            maxLength: 24,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(
              labelText: 'What are you saving for?',
            ),
          ),
          const SizedBox(height: Gap.sm),
          AmountInput(controller: _target, label: 'Target', min: 1),
          const SizedBox(height: Gap.md),
          PickerRow(
            label: 'Target date (optional)',
            value: _deadline == null ? 'No date' : Fmt.date(_deadline!),
            leading: const Icon(Icons.event_outlined, size: 20),
            onTap: _pickDate,
          ),
          if (_deadline != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _deadline = null),
                child: const Text('Remove date'),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Collect round-ups'),
            subtitle: const Text(
              'Rounds card purchases up to the next dollar and saves the '
              'difference when you collect it.',
            ),
            value: _roundUps,
            onChanged: (value) => setState(() => _roundUps = value),
          ),
          const SizedBox(height: Gap.lg),
          FilledButton(
            onPressed: _save,
            child: Text(widget.vault == null ? 'Open vault' : 'Save changes'),
          ),
          if (widget.vault != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: TextButton(
                onPressed: _close,
                child: const Text('Close vault'),
              ),
            ),
        ],
      ),
    ),
  );
}
