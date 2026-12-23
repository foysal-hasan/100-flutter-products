import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/recipe_form_page.dart';
import '../pages/recipe_page.dart';
import 'food_badge.dart';
import 'food_search.dart';
import 'macro_style.dart';
import 'portion_sheet.dart';

/// Foods, recipes and saved meals. With [meal] set, choosing one logs it;
/// otherwise it opens the details.
class FoodHub extends StatefulWidget {
  const FoodHub({super.key, required this.date, this.meal, this.onLogged});

  final DateTime date;
  final Meal? meal;
  final VoidCallback? onLogged;

  @override
  State<FoodHub> createState() => _FoodHubState();
}

class _FoodHubState extends State<FoodHub> {
  int _tab = 0;

  Future<void> _pickRecipe(Recipe recipe) async {
    if (widget.meal == null) {
      context.push<void>(RecipePage(recipeId: recipe.id));
      return;
    }
    final entry = await context.sheet<FoodEntry>(
      (_) => PortionSheet(recipe: recipe, date: widget.date, meal: widget.meal),
    );
    if (entry == null || !mounted) return;
    context.logEntries([
      entry,
    ], '${recipe.name} added to ${entry.meal.label.toLowerCase()}');
    widget.onLogged?.call();
  }

  void _logMeal(SavedMeal saved) {
    final meal = widget.meal ?? Meal.forHour(DateTime.now().hour);
    context.logEntries([
      for (final item in saved.items)
        item.copyTo(id: newId(), date: widget.date, meal: meal),
    ], '${saved.name} added to ${meal.label.toLowerCase()}');
    widget.onLogged?.call();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Foods')),
              ButtonSegment(value: 1, label: Text('Recipes')),
              ButtonSegment(value: 2, label: Text('Meals')),
            ],
            selected: {_tab},
            onSelectionChanged: (v) => setState(() => _tab = v.first),
          ),
        ),
      ),
      Expanded(
        child: switch (_tab) {
          0 => FoodSearch(
            date: widget.date,
            meal: widget.meal,
            onLogged: widget.onLogged,
          ),
          1 => _Recipes(onPicked: _pickRecipe),
          _ => _Meals(onPicked: _logMeal),
        },
      ),
    ],
  );
}

class _Recipes extends StatelessWidget {
  const _Recipes({required this.onPicked});

  final ValueChanged<Recipe> onPicked;

  @override
  Widget build(BuildContext context) => CollectionView<Recipe>(
    empty: EmptyState(
      icon: Icons.menu_book_rounded,
      title: 'No recipes yet',
      message: 'Weigh ingredients once, then log a serving in a tap.',
      actionLabel: 'New recipe',
      onAction: () => context.push<void>(const RecipeFormPage()),
    ),
    builder: (context, recipes) => ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      itemCount: recipes.length,
      separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
      itemBuilder: (context, index) => _RecipeCard(
        recipes[index],
        seed: index,
        onTap: () => onPicked(recipes[index]),
      ),
    ),
  );
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard(this.recipe, {required this.seed, required this.onTap});

  final Recipe recipe;
  final int seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        PlateArt(recipe.color, size: 72, seed: recipe.name.length),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recipe.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium,
              ),
              Text(
                '${recipe.minutes} min · serves ${recipe.servings}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.sm),
              MacroBar(recipe.perServing, height: 7),
            ],
          ),
        ),
        const SizedBox(width: Gap.md),
        Text(
          context.energy(recipe.perServing.calories),
          style: context.text.titleSmall,
        ),
      ],
    ),
  );
}

class _Meals extends StatelessWidget {
  const _Meals({required this.onPicked});

  final ValueChanged<SavedMeal> onPicked;

  void _delete(BuildContext context, SavedMeal meal) {
    final meals = context.read<CollectionCubit<SavedMeal>>()..remove(meal.id);
    context.undoToast('${meal.name} deleted', () => meals.add(meal));
  }

  @override
  Widget build(BuildContext context) => CollectionView<SavedMeal>(
    empty: const EmptyState(
      icon: Icons.bookmark_border_rounded,
      title: 'No saved meals',
      message:
          'Open the menu of any meal in your diary and choose '
          'Save as a meal.',
    ),
    builder: (context, meals) => ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      children: [
        for (final meal in meals)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              onTap: () => onPicked(meal),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meal.name, style: context.text.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          meal.items.map((i) => i.name).join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.energy(meal.macros.calories),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Log ${meal.name}',
                    color: context.colors.primary,
                    onPressed: () => onPicked(meal),
                    icon: const Icon(Icons.add_circle_rounded),
                  ),
                  IconButton(
                    tooltip: 'Delete ${meal.name}',
                    onPressed: () => _delete(context, meal),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
