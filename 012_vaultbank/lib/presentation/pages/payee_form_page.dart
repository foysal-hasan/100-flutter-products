import 'package:vaultbank/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/payment.dart';
import '../bank_context.dart';

/// Adds a payee and pops its id, or edits [payee].
class PayeeFormPage extends StatefulWidget {
  const PayeeFormPage({super.key, this.payee});

  final Payee? payee;

  @override
  State<PayeeFormPage> createState() => _PayeeFormPageState();
}

class _PayeeFormPageState extends State<PayeeFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.payee?.name);
  late final _bank = TextEditingController(text: widget.payee?.bank);
  late final _number = TextEditingController(text: widget.payee?.number);

  @override
  void dispose() {
    _name.dispose();
    _bank.dispose();
    _number.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value) {
    final error = validateAccountNumber(value);
    if (error != null || widget.payee != null) return error;
    final number = value!.replaceAll(' ', '');
    final bank = context.readBank();
    if (bank.accounts.any((a) => a.number == number)) {
      return 'This is your own account. Use Move money instead.';
    }
    final existing = bank.payees.where((p) => p.number == number).firstOrNull;
    return existing == null ? null : 'Already saved as ${existing.name}';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Payee>>();
    final old = widget.payee;
    final payee =
        old?.copyWith(name: _name.text.trim(), bank: _bank.text.trim()) ??
        Payee(
          id: newId(),
          name: _name.text.trim(),
          bank: _bank.text.trim(),
          number: _number.text.replaceAll(' ', ''),
          addedAt: DateTime.now(),
        );
    final saved = await (old == null ? cubit.add(payee) : cubit.update(payee));
    if (saved && mounted) context.pop(payee.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.payee == null ? 'New payee' : 'Edit payee'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            key: const ValueKey('name'),
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: Gap.sm),
          TextFormField(
            key: const ValueKey('bank'),
            controller: _bank,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Bank'),
          ),
          const SizedBox(height: Gap.sm),
          TextFormField(
            key: const ValueKey('number'),
            controller: _number,
            enabled: widget.payee == null,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(8),
            ],
            validator: _validateNumber,
            decoration: InputDecoration(
              labelText: 'Account number',
              helperText: widget.payee == null
                  ? '8 digits'
                  : 'Add a new payee to use another number.',
            ),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save payee')),
          if (widget.payee == null) ...[
            const SizedBox(height: Gap.md),
            Text(
              'For your protection, new payees can get '
              '${Fmt.money(PaymentPolicy.newPayeeCap, decimals: 0)} at most '
              'per payment in the first 24 hours.',
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
