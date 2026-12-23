import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../cubits/prefs_cubit.dart';
import 'macro_style.dart';
import 'portion_picker.dart';

/// Picks a meal and a portion of a food or recipe. Pops a [FoodEntry].
class PortionSheet extends StatefulWidget {
  const PortionSheet({
    super.key,
    this.food,
    this.recipe,
    required this.date,
    this.meal,
  }) : assert((food == null) != (recipe == null));

  final Food? food;
  final Recipe? recipe;
  final DateTime date;
  final Meal? meal;

  @override
  State<PortionSheet> createState() => _PortionSheetState();
}

class _PortionSheetState extends State<PortionSheet> {
  late Meal _meal = widget.meal ?? Meal.forHour(DateTime.now().hour);
  late final int _serving =
      widget.food?.servingGrams ?? widget.recipe!.servingGrams;
  late int _grams = _serving;

  Macros get _macros =>
      widget.food?.forGrams(_grams) ??
      widget.recipe!.perServing * (_grams / _serving);

  FoodEntry get _entry => FoodEntry(
    id: newId(),
    name: widget.food?.name ?? widget.recipe!.name,
    meal: _meal,
    date: widget.date,
    grams: _grams,
    macros: _macros,
    foodId: widget.food?.id,
    recipeId: widget.recipe?.id,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.food?.name ?? widget.recipe!.name,
        style: context.text.titleLarge,
      ),
      const SizedBox(height: Gap.sm),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              context.energy(_macros.calories),
              style: context.text.displaySmall,
            ),
          ),
          Text(macroLine(_macros), style: context.text.titleSmall),
        ],
      ),
      const SizedBox(height: Gap.md),
      MacroBar(_macros),
      const SizedBox(height: Gap.lg),
      PortionPicker(
        grams: _grams,
        serving: _serving,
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
      FilledButton(
        onPressed: () => context.pop(_entry),
        child: Text('Add to ${_meal.label.toLowerCase()}'),
      ),
    ],
  );
}
