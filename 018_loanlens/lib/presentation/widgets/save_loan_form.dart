import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../lens.dart';

/// Saves or renames an offer.
class SaveLoanForm extends StatefulWidget {
  const SaveLoanForm({super.key, required this.loan, this.rename = false});

  final Loan loan;
  final bool rename;

  @override
  State<SaveLoanForm> createState() => _SaveLoanFormState();
}

class _SaveLoanFormState extends State<SaveLoanForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.rename ? widget.loan.name : null,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = (value ?? '').trim().toLowerCase();
    final taken = context.store<Loan>().items.any(
      (l) => l.id != widget.loan.id && l.name.toLowerCase() == name,
    );
    return Validators.required(value) ??
        (taken ? 'You already saved a loan with this name' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<Loan>();
    final name = _name.text.trim();
    if (widget.rename) {
      cubit.update(widget.loan.copyWith(name: name));
    } else {
      cubit.add(widget.loan.copyWith(id: newId(), name: name));
    }
    context
      ..pop<void>()
      ..toast(widget.rename ? 'Renamed' : 'Saved. Find it under Compare');
  }

  @override
  Widget build(BuildContext context) {
    final loan = widget.loan;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            widget.rename ? 'Rename loan' : 'Save this loan',
            style: context.text.headlineSmall,
          ),
          Text(
            '${context.money(loan.principal, decimals: 0)} at ${loan.annualRate}% for ${formatTerm(loan.months)}',
          ),
          TextFormField(
            key: const ValueKey('loan_name'),
            controller: _name,
            autofocus: true,
            maxLength: 32,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Bank and purpose',
            ),
            validator: _validate,
          ),
          FilledButton(onPressed: _save, child: const Text('Save loan')),
        ],
      ),
    );
  }
}
