import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/vinyl.dart';

/// Logs a sale and takes the record out of the crate.
class SellPage extends StatefulWidget {
  const SellPage({super.key, required this.record});

  final VinylRecord record;

  @override
  State<SellPage> createState() => _SellPageState();
}

class _SellPageState extends State<SellPage> {
  final _form = GlobalKey<FormState>();
  late final _price = TextEditingController(
    text: (widget.record.valueCents / 100).toStringAsFixed(2),
  );
  final _fees = TextEditingController(text: '0.00');
  final _buyer = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    _fees.dispose();
    _buyer.dispose();
    super.dispose();
  }

  static int _cents(String text) =>
      ((double.tryParse(text.trim().replaceAll(',', '')) ?? 0) * 100).round();

  Sale _draft() => Sale.of(
    widget.record,
    id: newId(),
    soldCents: _cents(_price.text),
    feesCents: _cents(_fees.text),
    soldAt: DateTime.now(),
    buyer: _buyer.text.trim(),
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final sale = _draft();
    final sales = context.read<CollectionCubit<Sale>>()..add(sale);
    final records = context.read<CollectionCubit<VinylRecord>>()
      ..remove(widget.record.id);
    context.undoable('${sale.title} sold', () {
      sales.remove(sale.id);
      records.add(widget.record);
    });
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Record a sale')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Center(child: Sleeve(record: widget.record, size: 150)),
          const SizedBox(height: 14),
          Text(
            widget.record.title,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.number(min: 0, max: 100000),
            decoration: const InputDecoration(labelText: 'Sold for'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _fees,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.number(min: 0, max: 100000),
            decoration: const InputDecoration(labelText: 'Fees and shipping'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _buyer,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Buyer (optional)'),
          ),
          const SizedBox(height: 22),
          ListenableBuilder(
            listenable: Listenable.merge([_price, _fees]),
            builder: (context, _) {
              final profit = _draft().profitCents;
              return Text(
                '${profit >= 0 ? 'Profit' : 'Loss'} '
                '${context.money(profit.abs())}, after the '
                '${context.money(widget.record.paidCents)} you paid',
                textAlign: TextAlign.center,
                style: context.text.titleMedium?.copyWith(
                  color: profit >= 0 ? context.positive : context.colors.error,
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          FilledButton(onPressed: _save, child: const Text('Save sale')),
        ],
      ),
    ),
  );
}
