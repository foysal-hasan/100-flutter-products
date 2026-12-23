import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/food_badge.dart';
import '../widgets/nutrition_label.dart';
import '../widgets/portion_sheet.dart';
import 'food_page.dart';
import 'recipe_form_page.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key, required this.recipeId});

  final String recipeId;

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  int? _cookFor;

  Future<void> _log(Recipe recipe) async {
    final entry = await context.sheet<FoodEntry>(
      (_) => PortionSheet(recipe: recipe, date: DateTime.now()),
    );
    if (entry == null || !mounted) return;
    context.logEntries([
      entry,
    ], '${recipe.name} added to ${entry.meal.label.toLowerCase()}');
  }

  Future<void> _plan(Recipe recipe) async {
    final today = DateTime.now().dateOnly;
    final day = await showDatePicker(
      context: context,
      helpText: 'Plan for dinner on',
      initialDate: addDays(today, 1),
      firstDate: addDays(today, 1),
      lastDate: addDays(today, 7),
    );
    if (day == null || !mounted) return;
    context.logEntries([
      recipe.log(
        id: newId(),
        date: day.add(const Duration(hours: 12)),
        meal: Meal.dinner,
      ),
    ], 'Planned for ${Fmt.weekday(day)}');
  }

  void _delete(Recipe recipe) {
    final recipes = context.read<CollectionCubit<Recipe>>()..remove(recipe.id);
    context
      ..pop<void>()
      ..undoToast('${recipe.name} deleted', () => recipes.add(recipe));
  }

  @override
  Widget build(BuildContext context) {
    final recipe = context.watch<CollectionCubit<Recipe>>().byId(
      widget.recipeId,
    );
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'This recipe was deleted',
        ),
      );
    }
    final cookFor = _cookFor ?? recipe.servings;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit recipe',
            onPressed: () => context.push<void>(RecipeFormPage(recipe: recipe)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete recipe',
            onPressed: () => _delete(recipe),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Center(
            child: PlateArt(recipe.color, size: 190, seed: recipe.name.length),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            recipe.name,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          Text(
            '${recipe.minutes} min · ${recipe.servingGrams} g a serving',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          Row(
            children: [
              Expanded(
                child: Text('Ingredients', style: context.text.titleLarge),
              ),
              Text('Cook for ', style: context.text.bodyMedium),
              QuantityStepper(
                value: cookFor,
                max: 12,
                onChanged: (v) => setState(() => _cookFor = v),
              ),
            ],
          ),
          for (final i in recipe.ingredients)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              onTap: () => context.push<void>(FoodPage(foodId: i.foodId)),
              title: Text(i.name, style: context.text.bodyLarge),
              trailing: Text(
                '${(i.grams * cookFor / recipe.servings).round()} g',
                style: context.text.titleSmall,
              ),
            ),
          if (recipe.steps.isNotEmpty) ...[
            const SectionHeader('Method'),
            for (final (i, step) in recipe.steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${i + 1}',
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    Expanded(child: Text(step, style: context.text.bodyLarge)),
                  ],
                ),
              ),
          ],
          const SectionHeader('Per serving'),
          NutritionLabel(macros: recipe.perServing),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _plan(recipe),
                child: const Text('Plan it'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => _log(recipe),
                child: const Text('Log a serving'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
