import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';

/// Picks when to cook a recipe. Pops with the resulting meal.
class PlanSheet extends StatefulWidget {
  const PlanSheet({
    super.key,
    required this.recipe,
    this.servings,
    this.existing,
  });

  final Recipe recipe;
  final int? servings;

  /// Set when moving a meal that is already planned.
  final PlannedMeal? existing;

  @override
  State<PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<PlanSheet> {
  static const _daysAhead = 14;

  late DateTime _date = widget.existing?.date ?? Clock.now().dateOnly;
  late MealSlot _slot = widget.existing?.slot ?? MealSlot.at(Clock.now());
  late int _servings =
      widget.existing?.servings ??
      widget.servings ??
      context.read<PreferencesCubit>().state.servings;

  @override
  Widget build(BuildContext context) {
    final today = Clock.now().dateOnly;
    final existing = widget.existing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          existing == null ? 'Plan this meal' : 'Change this meal',
          style: context.text.headlineSmall,
        ),
        Text(
          widget.recipe.title,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        ChoiceChips<DateTime>(
          values: {
            _date,
            for (var i = 0; i < _daysAhead; i++)
              DateTime(today.year, today.month, today.day + i),
          }.toList()..sort(),
          selected: _date,
          labelOf: dayLabel,
          onSelected: (d) => setState(() => _date = d),
        ),
        const SizedBox(height: Gap.lg),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<MealSlot>(
            showSelectedIcon: false,
            segments: [
              for (final slot in MealSlot.values)
                ButtonSegment(value: slot, label: Text(slot.label)),
            ],
            selected: {_slot},
            onSelectionChanged: (v) => setState(() => _slot = v.first),
          ),
        ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            Expanded(child: Text('Servings', style: context.text.titleMedium)),
            QuantityStepper(
              value: _servings,
              max: 24,
              onChanged: (v) => setState(() => _servings = v),
            ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(
              PlannedMeal(
                id: existing?.id ?? newId(),
                date: _date,
                slot: _slot,
                recipeId: widget.recipe.id,
                servings: _servings,
                cooked: existing?.cooked ?? false,
              ),
            ),
            child: Text(existing == null ? 'Add to plan' : 'Save'),
          ),
        ),
      ],
    );
  }
}
