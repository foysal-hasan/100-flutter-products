import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/cook_entry.dart';
import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_filter.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/recipe_widgets.dart';

/// Chooses a recipe for one meal of [date].
class PickRecipePage extends StatefulWidget {
  const PickRecipePage({super.key, required this.date});

  final DateTime date;

  @override
  State<PickRecipePage> createState() => _PickRecipePageState();
}

class _PickRecipePageState extends State<PickRecipePage> {
  MealSlot _slot = MealSlot.dinner;
  String _query = '';

  void _pick(Recipe recipe) {
    context.read<CollectionCubit<PlannedMeal>>().add(
      PlannedMeal(
        id: newId(),
        date: widget.date,
        slot: _slot,
        recipeId: recipe.id,
        servings: context.read<PreferencesCubit>().state.servings,
      ),
    );
    context
      ..pop<void>()
      ..toast('${recipe.title} planned');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(dayLabel(widget.date))),
    body: CollectionView<Recipe>(
      builder: (context, recipes) {
        final journal = context.watch<CollectionCubit<CookEntry>>().items;
        final results = RecipeFilter(
          query: _query,
          sort: RecipeSort.mostCooked,
        ).apply(recipes, CookingStats.from(journal, Clock.now()).timesCooked);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            SegmentedButton<MealSlot>(
              showSelectedIcon: false,
              segments: [
                for (final slot in MealSlot.values)
                  ButtonSegment(value: slot, label: Text(slot.label)),
              ],
              selected: {_slot},
              onSelectionChanged: (v) => setState(() => _slot = v.first),
            ),
            const SizedBox(height: Gap.lg),
            SearchField(
              hint: 'What sounds good?',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Gap.lg),
            if (results.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No recipes found',
              ),
            for (final r in results)
              RecipeRow(
                r,
                caption: switch (lastCooked(journal, r.id)) {
                  final date? =>
                    '${durationLabel(r.minutes)}, last cooked '
                        '${dayInText(date)}',
                  null => '${durationLabel(r.minutes)}, never cooked',
                },
                onTap: () => _pick(r),
                trailing: Icon(
                  Icons.add_circle_outline_rounded,
                  color: context.colors.primary,
                ),
              ),
          ],
        );
      },
    ),
  );
}
