import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/food_badge.dart';
import '../widgets/macro_style.dart';
import '../widgets/nutrition_label.dart';
import '../widgets/portion_sheet.dart';
import 'day_page.dart';
import 'food_form_page.dart';
import 'recipe_page.dart';

/// Nutrition label and personal history of a food.
class FoodPage extends StatefulWidget {
  const FoodPage({super.key, required this.foodId});

  final String foodId;

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  bool _perServing = true;

  Future<void> _log(Food food) async {
    final entry = await context.sheet<FoodEntry>(
      (_) => PortionSheet(food: food, date: DateTime.now()),
    );
    if (entry == null || !mounted) return;
    context.logEntries([
      entry,
    ], '${food.name} added to ${entry.meal.label.toLowerCase()}');
  }

  void _delete(Food food) {
    final foods = context.read<CollectionCubit<Food>>()..remove(food.id);
    context
      ..pop<void>()
      ..undoToast('${food.name} deleted', () => foods.add(food));
  }

  @override
  Widget build(BuildContext context) {
    final food = context.watch<CollectionCubit<Food>>().byId(widget.foodId);
    if (food == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.no_food_outlined,
          title: 'This food was deleted',
          message: 'What you logged with it stays in your diary.',
        ),
      );
    }
    final now = DateTime.now();
    final past = [
      for (final e in context.watchDiary().entries)
        if (e.foodId == food.id && !e.date.isAfter(addDays(now, 1))) e,
    ]..sort((a, b) => b.date.compareTo(a.date));
    final recipes = [
      for (final r in context.watch<CollectionCubit<Recipe>>().items)
        if (r.ingredients.any((i) => i.foodId == food.id)) r,
    ];
    final grams = _perServing ? food.servingGrams : 100;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: food.favorite ? 'Remove favorite' : 'Add favorite',
            onPressed: () => context.read<CollectionCubit<Food>>().update(
              food.withFavorite(value: !food.favorite),
            ),
            icon: Icon(
              food.favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
          ),
          if (food.custom) ...[
            IconButton(
              tooltip: 'Edit food',
              onPressed: () => context.push<void>(FoodFormPage(food: food)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete food',
              onPressed: () => _delete(food),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              FoodBadge(food.category, size: 64),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(food.name, style: context.text.headlineSmall),
                    Text(
                      food.category,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<bool>(
            values: const [true, false],
            selected: _perServing,
            labelOf: (s) =>
                s ? 'Per serving, ${food.servingGrams} g' : 'Per 100 g',
            onSelected: (v) => setState(() => _perServing = v),
          ),
          const SizedBox(height: Gap.md),
          NutritionLabel(macros: food.forGrams(grams)),
          if (recipes.isNotEmpty) ...[
            const SectionHeader('Used in'),
            for (final r in recipes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: PlateArt(r.color, size: 44, seed: r.name.length),
                title: Text(r.name),
                subtitle: Text(
                  '${context.energy(r.perServing.calories)} a serving',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(RecipePage(recipeId: r.id)),
              ),
          ],
          SectionHeader(
            past.isEmpty
                ? 'Not logged yet'
                : 'Logged ${past.length} ${past.length == 1 ? 'time' : 'times'}',
          ),
          for (final e in past.take(8))
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => context.push<void>(DayPage(day: e.date.dateOnly)),
              title: Text(Fmt.weekday(e.date)),
              subtitle: Text(
                '${e.meal.label} · ${e.grams} g · ${macroLine(e.macros)}',
              ),
              trailing: Text(
                context.energy(e.macros.calories),
                style: context.text.titleSmall,
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: () => _log(food),
          child: const Text('Log this food'),
        ),
      ),
    );
  }
}
