import 'package:simmer/core/core.dart';

import '../../domain/measure.dart';
import '../../domain/recipe.dart';
import '../../domain/shopping.dart';

/// Adds a single item that belongs to no recipe.
class AddItemSheet extends StatefulWidget {
  const AddItemSheet({super.key});

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String _unit = '';
  Aisle _aisle = Aisle.other;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<ShoppingItem>>().add(
      ShoppingItem(
        id: newId(),
        name: _name.text.trim(),
        amount: double.tryParse(_amount.text.trim()) ?? 0,
        unit: _unit,
        aisle: _aisle,
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        Text('Add an item', style: context.text.headlineSmall),
        TextFormField(
          controller: _name,
          autofocus: true,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Item'),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.md,
          children: [
            Expanded(
              child: TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? null
                    : Validators.number(min: 0)(v),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
            ),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _unit,
                isExpanded: true,
                onChanged: (v) => setState(() => _unit = v!),
                decoration: const InputDecoration(labelText: 'Unit'),
                items: [
                  for (final unit in kitchenUnits)
                    DropdownMenuItem(
                      value: unit,
                      child: Text(unit.isEmpty ? 'pcs' : unit),
                    ),
                ],
              ),
            ),
          ],
        ),
        ChoiceChips<Aisle>(
          values: Aisle.values,
          selected: _aisle,
          labelOf: (a) => a.label,
          onSelected: (a) => setState(() => _aisle = a),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _save,
            child: const Text('Add to list'),
          ),
        ),
      ],
    ),
  );
}
