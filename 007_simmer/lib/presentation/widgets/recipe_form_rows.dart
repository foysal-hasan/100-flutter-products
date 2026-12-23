import 'package:simmer/core/core.dart';

import '../../domain/measure.dart';
import '../../domain/recipe.dart';
import 'food_art.dart';

/// Text controllers of one ingredient while editing.
class IngredientDraft {
  IngredientDraft([Ingredient? from])
    : name = TextEditingController(text: from?.name),
      amount = TextEditingController(
        text: from == null || from.amount == 0
            ? null
            : from.amount.toString().replaceFirst(RegExp(r'\.0$'), ''),
      ),
      unit = from?.unit ?? 'g',
      aisle = from?.aisle ?? Aisle.produce;

  final TextEditingController name;
  final TextEditingController amount;
  String unit;
  Aisle aisle;

  Ingredient get value => Ingredient(
    name: name.text.trim(),
    amount: double.tryParse(amount.text.trim().replaceAll(',', '.')) ?? 0,
    unit: unit,
    aisle: aisle,
  );

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class StepDraft {
  StepDraft([CookStep? from])
    : text = TextEditingController(text: from?.text),
      minutes = TextEditingController(
        text: from == null || from.minutes == 0 ? null : '${from.minutes}',
      );

  final TextEditingController text;
  final TextEditingController minutes;

  CookStep get value => CookStep(
    text: text.text.trim(),
    minutes: int.tryParse(minutes.text.trim()) ?? 0,
  );

  void dispose() {
    text.dispose();
    minutes.dispose();
  }
}

class IngredientRow extends StatefulWidget {
  const IngredientRow({super.key, required this.draft, this.onRemove});

  final IngredientDraft draft;
  final VoidCallback? onRemove;

  @override
  State<IngredientRow> createState() => _IngredientRowState();
}

class _IngredientRowState extends State<IngredientRow> {
  static String? _amountRule(String? value) {
    final text = value?.trim().replaceAll(',', '.') ?? '';
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    return parsed == null || parsed < 0 ? 'Number' : null;
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 10,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: draft.name,
                    validator: Validators.required,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Ingredient'),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ingredient',
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: draft.amount,
                    validator: _amountRule,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: draft.unit,
                    isExpanded: true,
                    onChanged: (v) => setState(() => draft.unit = v!),
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: [
                      for (final unit in {...kitchenUnits, draft.unit})
                        DropdownMenuItem(
                          value: unit,
                          child: Text(unit.isEmpty ? 'pcs' : unit),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: DropdownButtonFormField<Aisle>(
                    initialValue: draft.aisle,
                    isExpanded: true,
                    onChanged: (v) => setState(() => draft.aisle = v!),
                    decoration: const InputDecoration(labelText: 'Aisle'),
                    items: [
                      for (final aisle in Aisle.values)
                        DropdownMenuItem(
                          value: aisle,
                          child: Text(
                            aisle.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StepRow extends StatelessWidget {
  const StepRow({
    super.key,
    required this.number,
    required this.draft,
    this.onRemove,
  });

  final int number;
  final StepDraft draft;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Expanded(
          child: TextFormField(
            controller: draft.text,
            validator: Validators.required,
            minLines: 1,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Step $number'),
          ),
        ),
        SizedBox(
          width: 84,
          child: TextFormField(
            controller: draft.minutes,
            keyboardType: TextInputType.number,
            validator: (v) => (v ?? '').trim().isEmpty
                ? null
                : int.tryParse(v!.trim()) == null
                ? 'Minutes'
                : null,
            decoration: const InputDecoration(
              labelText: 'Timer',
              suffixText: 'min',
            ),
          ),
        ),
        IconButton(
          tooltip: 'Remove step $number',
          visualDensity: VisualDensity.compact,
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    ),
  );
}

/// Chooses the illustration of a recipe.
class LookPicker extends StatelessWidget {
  const LookPicker({
    super.key,
    required this.looks,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, int)> looks;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 84,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: looks.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, i) {
        final (art, color) = looks[i];
        return Semantics(
          button: true,
          selected: art == selected,
          label: 'Picture: $art',
          child: GestureDetector(
            onTap: () => onSelected(art),
            child: Container(
              width: 84,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  width: 2.5,
                  color: art == selected
                      ? context.colors.primary
                      : Colors.transparent,
                ),
              ),
              child: FoodArt(art, color: Color(color), radius: 18),
            ),
          ),
        );
      },
    ),
  );
}
