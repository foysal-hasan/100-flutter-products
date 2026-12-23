import 'package:unitly/core/core.dart';

import '../../domain/query.dart';
import '../../domain/records.dart';
import '../../domain/units.dart';

/// Sheet for one measurement. Accepts fractions such as `31 1/2`.
class MeasurementForm extends StatefulWidget {
  const MeasurementForm({super.key, required this.units, this.item});

  final List<Unit> units;
  final Measurement? item;

  @override
  State<MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<MeasurementForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _value = TextEditingController(
    text: widget.item == null ? null : formatValue(widget.item!.value),
  );
  late String _unit = widget.item?.unit ?? widget.units.first.symbol;
  late int _quantity = widget.item?.quantity ?? 1;

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      Measurement(
        id: widget.item?.id ?? newId(),
        name: _name.text.trim(),
        value: parseAmount(_value.text)!,
        unit: _unit,
        quantity: _quantity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.item == null ? 'New measurement' : 'Edit measurement',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What is it?'),
          validator: Validators.required,
        ),
        TextFormField(
          controller: _value,
          decoration: const InputDecoration(
            labelText: 'Value',
            hintText: '31 1/2',
          ),
          validator: (v) =>
              parseAmount(v ?? '') == null ? 'Enter a number' : null,
        ),
        ChoiceChips<String>(
          values: [for (final u in widget.units) u.symbol],
          selected: _unit,
          onSelected: (u) => setState(() => _unit = u),
        ),
        Row(
          children: [
            Expanded(child: Text('How many', style: context.text.titleSmall)),
            QuantityStepper(
              value: _quantity,
              onChanged: (v) => setState(() => _quantity = v),
            ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save measurement')),
      ],
    ),
  );
}
