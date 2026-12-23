import 'package:currencygo/core/core.dart';

import '../../domain/payment.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';

/// Records cash from an ATM or exchange desk and works out its cost.
class CashSheet extends StatefulWidget {
  const CashSheet({super.key, required this.trip});

  final Trip trip;

  @override
  State<CashSheet> createState() => _CashSheetState();
}

class _CashSheetState extends State<CashSheet> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final List<PaymentOption> _sources = context
      .read<CollectionCubit<PaymentOption>>()
      .items
      .where((o) => o.kind != PaymentKind.card)
      .toList();
  late PaymentOption? _source = _sources.firstOrNull;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double _usd(double amount) {
    final rate = context.currency(widget.trip.code)?.rate ?? 1;
    return _source?.costOf(amount / rate) ?? amount / rate;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final amount = double.parse(_amount.text.trim());
    final saved = await context.read<CollectionCubit<CashTopUp>>().add(
      CashTopUp(
        id: newId(),
        tripId: widget.trip.id,
        code: widget.trip.code,
        amount: amount,
        usd: (_usd(amount) * 100).round() / 100,
        source: _source?.name ?? 'Cash from home',
        date: DateTime.now(),
      ),
    );
    if (saved && mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    final home = context.watchHome();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.lg,
        children: [
          Text('Add cash', style: context.text.titleLarge),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.text.headlineSmall,
            onChanged: (_) => setState(() {}),
            validator: Validators.number(min: 0.01, max: 1000000000),
            decoration: InputDecoration(
              labelText: 'Amount received',
              suffixText: widget.trip.code,
              helperText: amount > 0
                  ? 'Costs about ${home.ofUsd(_usd(amount))} with fees'
                  : 'Fees come from the source below',
            ),
          ),
          if (_source != null)
            ChoiceChips<PaymentOption>(
              values: _sources,
              selected: _source!,
              labelOf: (o) => o.name,
              onSelected: (o) => setState(() => _source = o),
            ),
          FilledButton(onPressed: _save, child: const Text('Save cash')),
        ],
      ),
    );
  }
}
