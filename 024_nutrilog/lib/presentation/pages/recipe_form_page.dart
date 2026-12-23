import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/ingredient_picker.dart';
import '../widgets/macro_style.dart';
import '../widgets/portion_picker.dart';

class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({super.key, this.recipe});

  final Recipe? recipe;

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  static const _colors = [
    0xFF65A30D,
    0xFFE08A1E,
    0xFFE5674C,
    0xFFD94F70,
    0xFF8E6BBF,
    0xFF5B8DEF,
  ];

  late final _name = TextEditingController(text: widget.recipe?.name);
  late final _steps = TextEditingController(
    text: widget.recipe?.steps.join('\n'),
  );
  late int _servings = widget.recipe?.servings ?? 2;
  late int _minutes = widget.recipe?.minutes ?? 20;
  late List<Ingredient> _ingredients = [...?widget.recipe?.ingredients];

  @override
  void dispose() {
    _name.dispose();
    _steps.dispose();
    super.dispose();
  }

  Recipe get _draft => Recipe(
    id: widget.recipe?.id ?? newId(),
    name: _name.text.trim(),
    servings: _servings,
    minutes: _minutes,
    ingredients: _ingredients,
    color:
        widget.recipe?.color ??
        _colors[_name.text.trim().length % _colors.length],
    steps: [
      for (final line in _steps.text.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ],
  );

  Future<void> _add() async {
    final food = await context.push<Food>(
      IngredientPicker(taken: {for (final i in _ingredients) i.foodId}),
    );
    if (food == null || !mounted) return;
    setState(
      () => _ingredients = [
        ..._ingredients,
        Ingredient.of(food, food.servingGrams * _servings),
      ],
    );
  }

  Future<void> _weigh(int index) async {
    final grams = await context.sheet<int>(
      (_) => _WeighSheet(ingredient: _ingredients[index]),
    );
    if (grams == null || !mounted) return;
    setState(
      () =>
          _ingredients = [..._ingredients]
            ..[index] = _ingredients[index].withGrams(grams),
    );
  }

  void _save() {
    final problem = Recipe.problem(_name.text, _ingredients);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    final recipes = context.read<CollectionCubit<Recipe>>();
    widget.recipe == null ? recipes.add(_draft) : recipes.update(_draft);
    context
      ..pop<void>()
      ..toast('${_draft.name} saved');
  }

  @override
  Widget build(BuildContext context) {
    final perServing = _draft.perServing;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe == null ? 'New recipe' : 'Edit recipe'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Servings')),
                    QuantityStepper(
                      value: _servings,
                      max: 12,
                      onChanged: (v) => setState(() => _servings = v),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text('$_minutes min'),
                    Expanded(
                      child: Slider(
                        value: _minutes.toDouble(),
                        min: 5,
                        max: 120,
                        divisions: 23,
                        onChanged: (v) => setState(() => _minutes = v.round()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SectionHeader('Ingredients', actionLabel: 'Add', onAction: _add),
          if (_ingredients.isEmpty)
            OutlinedButton.icon(
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add the first ingredient'),
            ),
          for (final (index, i) in _ingredients.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => _weigh(index),
              title: Text(i.name),
              subtitle: Text(macroLine(i.macros)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${i.grams} g', style: context.text.titleSmall),
                  IconButton(
                    tooltip: 'Remove ${i.name}',
                    onPressed: () => setState(
                      () => _ingredients = [..._ingredients]..removeAt(index),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
          if (_ingredients.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              color: context.colors.primary.withValues(alpha: 0.08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.energy(perServing.calories)} a serving',
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: Gap.sm),
                  MacroBar(perServing),
                  const SizedBox(height: Gap.sm),
                  Text(macroLine(perServing)),
                ],
              ),
            ),
          ],
          const SectionHeader('Method'),
          TextField(
            controller: _steps,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'One step per line'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save recipe')),
      ),
    );
  }
}

class _WeighSheet extends StatefulWidget {
  const _WeighSheet({required this.ingredient});

  final Ingredient ingredient;

  @override
  State<_WeighSheet> createState() => _WeighSheetState();
}

class _WeighSheetState extends State<_WeighSheet> {
  late int _grams = widget.ingredient.grams;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.ingredient.name, style: context.text.titleLarge),
      Text(
        'For the whole recipe',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.lg),
      PortionPicker(
        grams: _grams,
        serving: 0,
        onChanged: (v) => setState(() => _grams = v),
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(
        onPressed: () => context.pop(_grams),
        child: const Text('Done'),
      ),
    ],
  );
}
