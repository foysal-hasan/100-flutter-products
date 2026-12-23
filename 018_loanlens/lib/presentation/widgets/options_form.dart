import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../cubits/calculator_cubit.dart';
import '../lens.dart';
import 'kit.dart';

/// Fee, interest-only months and final payment of the calculator loan.
class OptionsForm extends StatefulWidget {
  const OptionsForm({super.key, required this.loan});

  final Loan loan;

  @override
  State<OptionsForm> createState() => _OptionsFormState();
}

class _OptionsFormState extends State<OptionsForm> {
  final _form = GlobalKey<FormState>();
  late final _fee = TextEditingController(text: _text(widget.loan.fee));
  late final _interestOnly = TextEditingController(
    text: _text(widget.loan.interestOnlyMonths.toDouble()),
  );
  late final _finalPayment = TextEditingController(
    text: _text(widget.loan.finalPayment),
  );
  String? _error;

  static String _text(double value) => value == 0
      ? ''
      : value % 1 == 0
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);

  @override
  void dispose() {
    _fee.dispose();
    _interestOnly.dispose();
    _finalPayment.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final fee = MoneyField.parse(_fee.text);
    final months = MoneyField.parse(_interestOnly.text).round();
    final finalPayment = MoneyField.parse(_finalPayment.text);
    final error = validateTerms(
      widget.loan.copyWith(
        fee: fee,
        interestOnlyMonths: months,
        finalPayment: finalPayment,
      ),
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    context.read<CalculatorCubit>().setOptions(
      fee: fee,
      interestOnlyMonths: months,
      finalPayment: finalPayment,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final symbol = context.prefs.symbol;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Special terms', style: context.text.headlineSmall),
          MoneyField(
            controller: _fee,
            label: 'Fee paid at the start',
            symbol: symbol,
            optional: true,
            allowZero: true,
          ),
          TextFormField(
            controller: _interestOnly,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Interest-only months',
              helperText: 'You pay less at first, and more later',
            ),
            validator: (v) => (v ?? '').trim().isEmpty
                ? null
                : int.tryParse(v!.trim()) == null
                ? 'Enter whole months'
                : Validators.number(min: 0, max: 120)(v),
          ),
          MoneyField(
            controller: _finalPayment,
            label: 'Final payment in the last month',
            symbol: symbol,
            optional: true,
            allowZero: true,
          ),
          if (_error != null)
            Text(_error!, style: TextStyle(color: context.colors.error)),
          FilledButton(onPressed: _save, child: const Text('Apply terms')),
        ],
      ),
    );
  }
}
