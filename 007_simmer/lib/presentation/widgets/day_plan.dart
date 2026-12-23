import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../actions.dart';
import '../formatting.dart';
import '../pages/pick_recipe_page.dart';
import '../pages/recipe_page.dart';
import 'plan_sheet.dart';
import 'recipe_widgets.dart';

/// One day of the plan with its meals and an add button.
class DayPlan extends StatelessWidget {
  const DayPlan({super.key, required this.day, required this.meals});

  final DateTime day;
  final List<PlannedMeal> meals;

  @override
  Widget build(BuildContext context) {
    final today = Clock.now().dateOnly;
    final isToday = day == today;
    final isPast = day.isBefore(today);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isToday ? 'Today' : Fmt.pattern('EEEE d', day),
                  style: context.text.titleMedium?.copyWith(
                    color: isToday
                        ? context.colors.primary
                        : isPast
                        ? context.colors.onSurfaceVariant
                        : null,
                  ),
                ),
              ),
              if (!isPast)
                IconButton(
                  tooltip: 'Add a meal on ${dayLabel(day)}',
                  visualDensity: VisualDensity.compact,
                  color: context.colors.primary,
                  onPressed: () =>
                      context.push<void>(PickRecipePage(date: day)),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
            ],
          ),
          if (meals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                isPast ? 'Nothing cooked' : 'Nothing planned',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, meal) in meals.indexed) ...[
                    if (i > 0) const Divider(indent: 78),
                    _MealRow(meal),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow(this.meal);

  final PlannedMeal meal;

  Future<void> _change(BuildContext context, Recipe recipe) async {
    final cubit = context.read<CollectionCubit<PlannedMeal>>();
    final next = await context.sheet<PlannedMeal>(
      (_) => PlanSheet(recipe: recipe, existing: meal),
    );
    if (next != null) await cubit.update(next);
  }

  @override
  Widget build(BuildContext context) {
    final recipe = context.select(
      (CollectionCubit<Recipe> c) => c.byId(meal.recipeId),
    );
    final cubit = context.read<CollectionCubit<PlannedMeal>>();
    return InkWell(
      onTap: recipe == null
          ? null
          : () => context.push<void>(RecipePage(id: recipe.id)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 2, 10),
        child: Row(
          spacing: Gap.md,
          children: [
            SizedBox.square(
              dimension: 54,
              child: recipe == null
                  ? const Icon(Icons.no_meals_rounded)
                  : RecipeArt(recipe, radius: 14),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe?.title ?? 'Deleted recipe',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${meal.slot.label}, serves ${meal.servings}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (meal.cooked)
              Icon(
                Icons.check_circle_rounded,
                color: context.colors.tertiary,
                size: 22,
              ),
            PopupMenuButton<VoidCallback>(
              tooltip: 'Options for ${recipe?.title ?? 'meal'}',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (recipe != null)
                  PopupMenuItem(
                    value: () => _change(context, recipe),
                    child: const Text('Move or resize'),
                  ),
                PopupMenuItem(
                  value: () =>
                      cubit.update(meal.copyWith(cooked: !meal.cooked)),
                  child: Text(
                    meal.cooked ? 'Mark as not cooked' : 'Mark as cooked',
                  ),
                ),
                PopupMenuItem(
                  value: () =>
                      context.removeWithUndo<PlannedMeal>(meal, 'Meal'),
                  child: const Text('Remove'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
