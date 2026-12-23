import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import '../tracker.dart';
import 'kit.dart';

class PriceForm extends StatefulWidget {
  const PriceForm({super.key, required this.subscription});

  final Subscription subscription;

  @override
  State<PriceForm> createState() => _PriceFormState();
}

class _PriceFormState extends State<PriceForm> {
  final _form = GlobalKey<FormState>();
  final _price = TextEditingController();
  late DateTime _from = widget.subscription.nextRenewal(DateTime.now());

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<Subscription>();
    final s = widget.subscription;
    cubit.update(
      s.withPrice(PriceChange(_from.dateOnly, MoneyField.parse(_price.text))),
    );
    context
      ..pop<void>()
      ..undoable('Price updated', () => cubit.update(s));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.subscription;
    final price = MoneyField.parse(_price.text);
    final yearly = (price - s.currentPrice) * s.cycle.chargesPerYear;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('New price', style: context.text.headlineSmall),
          MoneyField(
            controller: _price,
            fieldKey: const ValueKey('new_price'),
            label: '${s.cycle.label} price',
            symbol: context.prefs.symbol,
            onChanged: (_) => setState(() {}),
          ),
          DateField(
            label: 'Applies from',
            value: _from,
            first: s.firstBilled,
            onChanged: (d) => setState(() => _from = d),
          ),
          if (price > 0 && yearly != 0)
            Notice(
              '${context.money(yearly.abs())} ${yearly > 0 ? 'more' : 'less'} a year',
              icon: yearly > 0
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: yearly > 0 ? context.colors.error : null,
            ),
          FilledButton(onPressed: _save, child: const Text('Save price')),
        ],
      ),
    );
  }
}
