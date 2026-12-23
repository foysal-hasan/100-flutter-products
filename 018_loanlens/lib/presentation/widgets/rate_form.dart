import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../lens.dart';
import 'kit.dart';

/// Records a new interest rate from a given day on, and lists earlier ones.
class RateForm extends StatefulWidget {
  const RateForm({super.key, required this.view});

  final DebtView view;

  @override
  State<RateForm> createState() => _RateFormState();
}

class _RateFormState extends State<RateForm> {
  final _form = GlobalKey<FormState>();
  late final _rate = TextEditingController(text: '${widget.view.rate}');
  DateTime _from = DateTime.now();

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final change = RateChange(_from.dateOnly, MoneyField.parse(_rate.text));
    context.store<Debt>().update(widget.view.debt.withRate(change));
    context
      ..pop<void>()
      ..toast('Rate updated');
  }

  @override
  Widget build(BuildContext context) {
    final debt = widget.view.debt;
    final changes = [...debt.rateChanges]
      ..sort((a, b) => b.from.compareTo(a.from));
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Interest rate', style: context.text.headlineSmall),
          TextFormField(
            key: const ValueKey('rate_value'),
            controller: _rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'New yearly rate',
              suffixText: '%',
            ),
            validator: Validators.number(min: 0, max: 60),
          ),
          DateField(
            label: 'Applies from',
            value: _from,
            onChanged: (d) => setState(() => _from = d),
          ),
          if (changes.isNotEmpty)
            ListCard(
              children: [
                for (final c in changes)
                  InfoRow(
                    label: 'Since ${Fmt.date(c.from)}',
                    value: '${Fmt.number(c.annualRate, decimals: 2)}%',
                  ),
                InfoRow(
                  label: 'At first',
                  value: '${Fmt.number(debt.annualRate, decimals: 2)}%',
                ),
              ],
            ),
          FilledButton(onPressed: _save, child: const Text('Save rate')),
        ],
      ),
    );
  }
}
