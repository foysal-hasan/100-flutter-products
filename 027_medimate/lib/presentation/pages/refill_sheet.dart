import 'package:medimate/core/core.dart';

import '../../domain/dose.dart';
import '../../domain/medication.dart';
import '../cubits/dose_actions.dart';
import '../widgets/med_context.dart';

class RefillSheet extends StatefulWidget {
  const RefillSheet({super.key, required this.medication});

  final Medication medication;

  @override
  State<RefillSheet> createState() => _RefillSheetState();
}

class _RefillSheetState extends State<RefillSheet> {
  final _form = GlobalKey<FormState>();
  final _cost = TextEditingController();
  late final TextEditingController _quantity;

  @override
  void initState() {
    super.initState();
    final last = context
        .read<CollectionCubit<Refill>>()
        .items
        .where((r) => r.medicationId == widget.medication.id)
        .fold<Refill?>(null, (a, b) => a == null || b.at.isAfter(a.at) ? b : a);
    _quantity = TextEditingController(text: formatAmount(last?.quantity ?? 30));
  }

  @override
  void dispose() {
    _quantity.dispose();
    _cost.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final saved = DoseActions(context).refill(
      Refill(
        id: newId(),
        medicationId: widget.medication.id,
        at: DateTime.now(),
        quantity: double.parse(_quantity.text),
        cost: double.tryParse(_cost.text),
      ),
    );
    context.pop<void>();
    await saved;
  }

  @override
  Widget build(BuildContext context) {
    final med = widget.medication;
    final added = double.tryParse(_quantity.text) ?? 0;
    final after = med.withStock(med.stock + added);
    final left = context.bookOf(after).daysLeft(after);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Refill ${med.name}', style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${formatQuantity(med.stock, med.form)} in stock',
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _quantity,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.number(min: 0.5, max: 5000),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Added',
                    suffixText: med.form.unit,
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _cost,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? null
                      : Validators.number(min: 0, max: 100000)(v),
                  decoration: const InputDecoration(
                    labelText: 'Cost (optional)',
                    prefixText: r'$ ',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            left == null
                ? 'New stock: ${formatQuantity(after.stock, med.form)}'
                : 'New stock: ${formatQuantity(after.stock, med.form)}, lasts $left days',
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _save, child: const Text('Add to stock')),
        ],
      ),
    );
  }
}
