import 'package:unitly/core/core.dart';

import '../../domain/kitchen.dart';
import '../widgets/category_style.dart';
import 'recipe_form.dart';

/// A recipe scaled to any number of servings, in cups or grams.
class RecipePage extends StatefulWidget {
  const RecipePage({super.key, required this.id});

  final String id;

  @override
  State<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends State<RecipePage> {
  int? _servings;
  RecipeUnits _units = RecipeUnits.written;
  final _added = <int>{};

  void _delete(Recipe recipe) {
    final cubit = context.read<CollectionCubit<Recipe>>()..remove(recipe.id);
    context
      ..showUndo('${recipe.name} deleted', () => cubit.add(recipe))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final recipe = context.watch<CollectionCubit<Recipe>>().byId(widget.id);
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Recipe removed',
        ),
      );
    }
    final servings = _servings ?? recipe.servings;
    final factor = servings / recipe.servings;
    final oven = recipe.ovenCelsius == null
        ? null
        : ovenSetting(recipe.ovenCelsius!);
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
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
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Makes $servings', style: context.text.titleLarge),
                      Text(
                        factor == 1
                            ? 'As written'
                            : 'Written for ${recipe.servings}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                QuantityStepper(
                  value: servings,
                  onChanged: (v) => setState(() => _servings = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<RecipeUnits>(
            showSelectedIcon: false,
            segments: [
              for (final units in RecipeUnits.values)
                ButtonSegment(value: units, label: Text(units.label)),
            ],
            selected: {_units},
            onSelectionChanged: (v) => setState(() => _units = v.first),
          ),
          if (oven != null) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  const IconSquare(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFB45309),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${oven.celsius}°C, ${oven.fahrenheit}°F or gas ${oven.gas}',
                      style: context.text.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SectionHeader(
            'Ingredients',
            actionLabel: _added.isEmpty ? null : 'Start over',
            onAction: () => setState(_added.clear),
          ),
          Card(
            child: Column(
              children: [
                for (final (i, line) in recipe.lines.indexed)
                  CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _added.contains(i),
                    onChanged: (v) =>
                        setState(() => v! ? _added.add(i) : _added.remove(i)),
                    title: Text(
                      line.name,
                      style: _added.contains(i)
                          ? TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: context.colors.onSurfaceVariant,
                            )
                          : null,
                    ),
                    secondary: Text(
                      lineAmount(line, factor, _units),
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Weights are averages for level cups. Baking times do not scale '
            'with servings.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
