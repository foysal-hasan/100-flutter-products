import 'package:invoicely/core/core.dart';

import '../../domain/invoice.dart';
import '../books.dart';
import 'kit.dart';

/// Records a full or partial payment.
class PaymentForm extends StatefulWidget {
  const PaymentForm({super.key, required this.view});

  final InvoiceView view;

  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.view.balance.toStringAsFixed(2),
  );
  final _reference = TextEditingController();
  PaymentMethod _method = PaymentMethod.transfer;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.store<Payment>().add(
      Payment(
        id: newId(),
        invoiceId: widget.view.invoice.id,
        amount: MoneyField.parse(_amount.text),
        date: _date,
        method: _method,
        reference: _reference.text.trim(),
      ),
    );
    context
      ..pop<void>()
      ..toast('Payment added');
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.view.balance;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Add payment', style: context.text.headlineSmall),
          TextFormField(
            key: const ValueKey('payment_amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${context.business.symbol} ',
              helperText: '${context.money(balance)} is owed',
            ),
            validator: (v) =>
                Validators.number()(v) ??
                widget.view.validatePayment(MoneyField.parse(v ?? '')),
          ),
          Row(
            spacing: 8,
            children: [
              for (final (label, share) in const [
                ('Full amount', 1.0),
                ('Half', 0.5),
              ])
                ActionChip(
                  label: Text(label),
                  onPressed: () =>
                      _amount.text = (balance * share).toStringAsFixed(2),
                ),
            ],
          ),
          ChoiceChips<PaymentMethod>(
            values: PaymentMethod.values,
            selected: _method,
            labelOf: (m) => m.label,
            onSelected: (m) => setState(() => _method = m),
          ),
          DateField(
            label: 'Received',
            value: _date,
            first: widget.view.invoice.issued,
            last: DateTime.now(),
            onChanged: (d) => setState(() => _date = d),
          ),
          TextFormField(
            controller: _reference,
            decoration: const InputDecoration(
              labelText: 'Reference (optional)',
            ),
          ),
          FilledButton(onPressed: _save, child: const Text('Save payment')),
        ],
      ),
    );
  }
}
