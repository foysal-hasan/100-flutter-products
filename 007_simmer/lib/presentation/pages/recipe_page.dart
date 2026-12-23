import 'package:simmer/core/core.dart';

import '../../domain/recipe.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/recipe_details.dart';
import '../widgets/recipe_sheets.dart';
import '../widgets/recipe_widgets.dart';
import 'cook_page.dart';
import 'recipe_form_page.dart';

class RecipePage extends StatefulWidget {
  const RecipePage({super.key, required this.id});

  final String id;

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  int? _servings;
  final Set<int> _ticked = {};

  void _delete(Recipe recipe) {
    context
      ..removeWithUndo<Recipe>(recipe, recipe.title)
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final recipe = context.select(
      (CollectionCubit<Recipe> c) => c.byId(widget.id),
    );
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'This recipe was deleted',
        ),
      );
    }
    final servings = _servings ?? recipe.servings;
    final system = context.select((PreferencesCubit c) => c.state.system);
    return Scaffold(
      appBar: AppBar(
        actions: [
          FavouriteButton(recipe),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => context.sheet<void>(
                  (_) => CookbookPicker(recipeId: recipe.id),
                ),
                child: const Text('Add to cookbook'),
              ),
              PopupMenuItem(
                value: () =>
                    context.push<void>(RecipeFormPage(existing: recipe)),
                child: Text(recipe.isMine ? 'Edit' : 'Make my own version'),
              ),
              if (recipe.isMine)
                PopupMenuItem(
                  value: () => _delete(recipe),
                  child: const Text('Delete'),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            IconButton.outlined(
              tooltip: 'Plan this meal',
              constraints: const BoxConstraints.tightFor(width: 50, height: 50),
              onPressed: () => context.planRecipe(recipe, servings: servings),
              icon: const Icon(Icons.event_rounded),
            ),
            IconButton.outlined(
              tooltip: 'Add to shopping list',
              constraints: const BoxConstraints.tightFor(width: 50, height: 50),
              onPressed: () => context.shopFor([(recipe, servings)]),
              icon: const Icon(Icons.add_shopping_cart_rounded),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.push<void>(
                  CookPage(recipe: recipe, servings: servings),
                ),
                child: const Text('Start cooking'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SizedBox(
            height: 230,
            child: RecipeArt(recipe, radius: 32, scale: 0.88),
          ),
          const SizedBox(height: Gap.lg),
          Text(recipe.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.sm),
          Text(
            recipe.summary,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          RecipeFacts(recipe: recipe),
          SectionHeader('Ingredients', padding: _sectionPadding),
          Row(
            children: [
              Expanded(
                child: Text(
                  servings == 1 ? 'For 1 person' : 'For $servings people',
                  style: context.text.bodyLarge,
                ),
              ),
              QuantityStepper(
                value: servings,
                max: 24,
                onChanged: (v) => setState(() => _servings = v),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          for (final (i, ingredient) in recipe.ingredients.indexed)
            IngredientLine(
              ingredient: ingredient,
              quantity: ingredient.quantityFor(
                servings,
                recipe.servings,
                system,
              ),
              ticked: _ticked.contains(i),
              onTap: () => setState(
                () => _ticked.contains(i) ? _ticked.remove(i) : _ticked.add(i),
              ),
            ),
          SectionHeader('Method', padding: _sectionPadding),
          for (final (i, step) in recipe.steps.indexed)
            MethodStep(number: i + 1, step: step),
          SectionHeader(
            'Your notes',
            actionLabel: recipe.notes.isEmpty ? 'Write' : 'Edit',
            onAction: () =>
                context.sheet<void>((_) => NotesSheet(recipe: recipe)),
          ),
          Text(
            recipe.notes.isEmpty
                ? 'What would you change next time?'
                : recipe.notes,
            style: context.text.bodyLarge?.copyWith(
              color: recipe.notes.isEmpty
                  ? context.colors.onSurfaceVariant
                  : null,
            ),
          ),
          RecipeHistory(recipeId: recipe.id),
        ],
      ),
    );
  }

  static const _sectionPadding = EdgeInsets.only(top: 28, bottom: 8);
}
