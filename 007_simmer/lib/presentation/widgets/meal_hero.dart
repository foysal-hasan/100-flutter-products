import 'package:simmer/core/core.dart';

import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../actions.dart';
import '../formatting.dart';
import '../pages/cook_page.dart';
import '../pages/recipe_page.dart';
import 'recipe_widgets.dart';

/// Poster for the next planned meal, or a suggestion when nothing is planned.
class MealHero extends StatelessWidget {
  const MealHero({
    super.key,
    required this.meal,
    required this.recipes,
    required this.suggestion,
  });

  final PlannedMeal? meal;
  final List<Recipe> recipes;
  final Recipe suggestion;

  @override
  Widget build(BuildContext context) {
    final planned = recipes.where((r) => r.id == meal?.recipeId).firstOrNull;
    final recipe = planned ?? suggestion;
    return Card(
      child: InkWell(
        onTap: () => context.push<void>(RecipePage(id: recipe.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 230,
              width: double.infinity,
              child: RecipeArt(
                recipe,
                scale: 0.88,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    margin: const EdgeInsets.all(14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      planned == null ? 'An idea for today' : meal!.slot.label,
                      style: context.text.labelMedium,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.sm,
                children: [
                  Text(recipe.title, style: context.text.headlineSmall),
                  Text(
                    '${durationLabel(recipe.minutes)}  ·  '
                    'serves ${meal?.servings ?? recipe.servings}  ·  '
                    '${recipe.difficulty}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: planned == null
                        ? OutlinedButton.icon(
                            onPressed: () => context.planRecipe(recipe),
                            icon: const Icon(Icons.event_rounded),
                            label: const Text('Plan it'),
                          )
                        : FilledButton.icon(
                            onPressed: () => context.push<void>(
                              CookPage(
                                recipe: recipe,
                                servings: meal!.servings,
                                mealId: meal!.id,
                              ),
                            ),
                            icon: const Icon(
                              Icons.local_fire_department_rounded,
                            ),
                            label: const Text('Start cooking'),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
