import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/food_page.dart';
import '../pages/recipe_page.dart';
import 'macro_style.dart';
import 'portion_picker.dart';

/// Changes the portion or meal of a logged entry, or removes it.
class EntrySheet extends StatefulWidget {
  const EntrySheet(this.entry, {super.key});

  final FoodEntry entry;

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  late int _grams = widget.entry.grams;
  late Meal _meal = widget.entry.meal;

  void _save() {
    context.read<CollectionCubit<FoodEntry>>().update(
      widget.entry
          .withGrams(_grams)
          .copyTo(id: widget.entry.id, date: widget.entry.date, meal: _meal),
    );
    context.pop<void>();
  }

  void _delete() {
    final cubit = context.read<CollectionCubit<FoodEntry>>()
      ..remove(widget.entry.id);
    context
      ..pop<void>()
      ..undoToast(
        '${widget.entry.name} removed',
        () => cubit.add(widget.entry),
      );
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final edited = entry.withGrams(_grams);
    final serving =
        context
            .watch<CollectionCubit<Food>>()
            .byId(entry.foodId ?? '')
            ?.servingGrams ??
        0;
    final source = entry.recipeId != null
        ? RecipePage(recipeId: entry.recipeId!)
        : entry.foodId != null
        ? FoodPage(foodId: entry.foodId!)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(entry.name, style: context.text.titleLarge)),
            if (source != null)
              TextButton(
                onPressed: () {
                  context.pop<void>();
                  context.push<void>(source);
                },
                child: const Text('Details'),
              ),
          ],
        ),
        Text(
          '${context.energy(edited.macros.calories)} · ${macroLine(edited.macros)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        if (entry.grams > 0)
          PortionPicker(
            grams: _grams,
            serving: serving,
            onChanged: (v) => setState(() => _grams = v),
          ),
        const SizedBox(height: Gap.md),
        ChoiceChips<Meal>(
          values: Meal.values,
          selected: _meal,
          labelOf: (m) => m.label,
          onSelected: (m) => setState(() => _meal = m),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
        const SizedBox(height: Gap.sm),
        OutlinedButton(
          onPressed: _delete,
          child: const Text('Remove from diary'),
        ),
      ],
    );
  }
}
