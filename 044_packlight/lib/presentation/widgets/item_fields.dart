import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../../domain/weight.dart';
import '../pack_context.dart';

/// Values shared by the item and gear forms.
class ItemFieldsController {
  ItemFieldsController({
    String? name,
    this.category = ItemCategory.clothing,
    int grams = 100,
    int millilitres = 0,
    this.restriction = Restriction.none,
    required WeightUnit unit,
  }) : _unit = unit,
       name = TextEditingController(text: name),
       weight = TextEditingController(
         text: unit == WeightUnit.metric
             ? '$grams'
             : (grams / _gramsPerOunce).toStringAsFixed(1),
       ),
       volume = TextEditingController(
         text: millilitres == 0 ? '' : '$millilitres',
       );

  static const _gramsPerOunce = 28.3495;

  final WeightUnit _unit;
  final TextEditingController name;
  final TextEditingController weight;
  final TextEditingController volume;
  ItemCategory category;
  Restriction restriction;

  String get weightSuffix => _unit == WeightUnit.metric ? 'g' : 'oz';

  int get grams {
    final value = double.parse(weight.text.replaceAll(',', ''));
    return _unit == WeightUnit.metric
        ? value.round()
        : (value * _gramsPerOunce).round();
  }

  int get millilitres => int.tryParse(volume.text.trim()) ?? 0;

  void dispose() {
    name.dispose();
    weight.dispose();
    volume.dispose();
  }
}

class ItemFields extends StatelessWidget {
  const ItemFields({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final ItemFieldsController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      TextFormField(
        key: const ValueKey('itemName'),
        controller: controller.name,
        textCapitalization: TextCapitalization.sentences,
        validator: Validators.required,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      ChoiceChips<ItemCategory>(
        values: ItemCategory.values,
        selected: controller.category,
        labelOf: (c) => c.label,
        onSelected: (c) {
          controller.category = c;
          onChanged();
        },
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: TextFormField(
              controller: controller.weight,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: Validators.number(min: 0, max: 50000),
              decoration: InputDecoration(
                labelText: 'Weight each',
                suffixText: controller.weightSuffix,
              ),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: controller.volume,
              keyboardType: TextInputType.number,
              validator: (v) => (v ?? '').trim().isEmpty
                  ? null
                  : Validators.number(min: 0, max: 5000)(v),
              decoration: const InputDecoration(
                labelText: 'If liquid',
                suffixText: 'ml',
              ),
            ),
          ),
        ],
      ),
      DropdownButtonFormField<Restriction>(
        initialValue: controller.restriction,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Airline rule'),
        items: const [
          DropdownMenuItem(
            value: Restriction.none,
            child: Text('Allowed anywhere'),
          ),
          DropdownMenuItem(
            value: Restriction.cabinOnly,
            child: Text('Cabin only: batteries, valuables'),
          ),
          DropdownMenuItem(
            value: Restriction.holdOnly,
            child: Text('Hold only: blades, tools'),
          ),
        ],
        onChanged: (r) {
          controller.restriction = r ?? Restriction.none;
          onChanged();
        },
      ),
    ],
  );
}
