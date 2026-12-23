import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../lens.dart';
import 'kit.dart';

/// Records an instalment or an extra payment.
class PaymentForm extends StatefulWidget {
  const PaymentForm({super.key, required this.view, this.isExtra = false});

  final DebtView view;
  final bool isExtra;

  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  final _form = GlobalKey<FormState>();
  late bool _isExtra = widget.isExtra;
  late final _amount = TextEditingController(
    text: _isExtra ? '' : widget.view.nextAmount.toStringAsFixed(2),
  );
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final amount = MoneyField.parse(_amount.text);
    final clears =
        widget.view.balance +
            (_isExtra ? 0 : widget.view.interestDue) -
            amount <
        0.005;
    context.store<DebtPayment>().add(
      DebtPayment(
        id: newId(),
        debtId: widget.view.debt.id,
        amount: amount,
        date: _date,
        isExtra: _isExtra,
      ),
    );
    context
      ..pop<void>()
      ..toast(
        clears ? '${widget.view.debt.name} is paid off' : 'Payment recorded',
      );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final amount = MoneyField.parse(_amount.text);
    final interest = _isExtra ? 0.0 : view.interestDue;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Pay ${view.debt.name}', style: context.text.headlineSmall),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Instalment')),
              ButtonSegment(value: true, label: Text('Extra')),
            ],
            selected: {_isExtra},
            onSelectionChanged: (v) => setState(() {
              _isExtra = v.first;
              _amount.text = _isExtra ? '' : view.nextAmount.toStringAsFixed(2);
            }),
          ),
          TextFormField(
            key: const ValueKey('payment_amount'),
            controller: _amount,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${context.prefs.symbol} ',
            ),
            validator: (v) =>
                Validators.number()(v) ??
                view.validatePayment(
                  MoneyField.parse(v ?? ''),
                  isExtra: _isExtra,
                ),
          ),
          DateField(
            label: 'Paid on',
            value: _date,
            last: DateTime.now(),
            onChanged: (d) => setState(() => _date = d),
          ),
          if (amount > interest)
            Notice(
              _isExtra
                  ? 'All of it reduces what you owe'
                  : '${context.money(interest)} covers interest, ${context.money(amount - interest)} reduces what you owe',
              icon: Icons.call_split_rounded,
            ),
          FilledButton(onPressed: _save, child: const Text('Record payment')),
        ],
      ),
    );
  }
}
