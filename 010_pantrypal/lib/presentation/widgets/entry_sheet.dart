import 'package:pantrypal/core/core.dart';

import '../../domain/pantry_item.dart';
import '../../domain/shopping.dart';
import '../cubits/preferences_cubit.dart';

/// Adds a line to the shopping list. A known name links to the pantry.
class EntrySheet extends StatefulWidget {
  const EntrySheet({super.key});

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  FoodGroup _group = FoodGroup.dryGoods;
  int _quantity = 1;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final name = _name.text.trim();
    final known = context
        .read<CollectionCubit<PantryItem>>()
        .items
        .where((i) => i.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    final price = double.tryParse(_price.text.trim().replaceAll(',', '.'));
    final cubit = context.read<CollectionCubit<ShoppingEntry>>();
    final existing = known == null
        ? null
        : cubit.items.where((e) => e.itemId == known.id).firstOrNull;
    if (existing != null) {
      cubit.update(existing.copyWith(quantity: _quantity, skipped: false));
    } else {
      cubit.add(
        ShoppingEntry(
          id: newId(),
          name: known?.name ?? name,
          quantity: _quantity,
          unit: known?.unit ?? 'pcs',
          group: known?.group ?? _group,
          price: price == null ? known?.price ?? 0 : (price * 100).round(),
          itemId: known?.id,
        ),
      );
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        Text('Add to the list', style: context.text.headlineSmall),
        TextFormField(
          controller: _name,
          autofocus: true,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What do you need?'),
        ),
        Row(
          spacing: Gap.lg,
          children: [
            Expanded(
              child: TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? null
                    : Validators.number(min: 0)(v?.replaceAll(',', '.')),
                decoration: InputDecoration(
                  labelText: 'Price each',
                  prefixText:
                      '${context.select((PreferencesCubit c) => c.state.currency)} ',
                ),
              ),
            ),
            QuantityStepper(
              value: _quantity,
              onChanged: (v) => setState(() => _quantity = v),
            ),
          ],
        ),
        ChoiceChips<FoodGroup>(
          values: FoodGroup.values,
          selected: _group,
          labelOf: (g) => g.label,
          onSelected: (g) => setState(() => _group = g),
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
