import 'package:unitly/core/core.dart';

import '../../domain/kitchen.dart';
import '../../domain/units.dart';
import '../widgets/category_style.dart';
import 'recipe_form.dart';
import 'recipe_page.dart';

class KitchenPage extends StatelessWidget {
  const KitchenPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kitchen')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        const _CupsToGrams(),
        const SizedBox(height: 12),
        const _Oven(),
        SectionHeader(
          'Recipes',
          actionLabel: 'New',
          onAction: () => context.push<void>(const RecipeFormPage()),
        ),
        CollectionView<Recipe>(
          empty: const AppCard(
            child: Text(
              'Add a recipe to scale it and switch between cups and grams.',
            ),
          ),
          builder: (context, recipes) => Column(
            children: [
              for (final recipe in recipes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => context.push<void>(RecipePage(id: recipe.id)),
                    child: Row(
                      children: [
                        const IconSquare(
                          Icons.menu_book_rounded,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recipe.name,
                                style: context.text.titleMedium,
                              ),
                              Text(
                                'Makes ${recipe.servings}, '
                                '${recipe.lines.length} ingredients',
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Volume to weight for one ingredient, editable from either side.
class _CupsToGrams extends StatefulWidget {
  const _CupsToGrams();

  @override
  State<_CupsToGrams> createState() => _CupsToGramsState();
}

class _CupsToGramsState extends State<_CupsToGrams> {
  Ingredient _ingredient = Ingredient.flour;
  Unit _volume = UnitCategory.volume.unit('cup');
  late final _amount = TextEditingController(text: '1');
  late final _grams = TextEditingController(text: _toGrams());

  @override
  void dispose() {
    _amount.dispose();
    _grams.dispose();
    super.dispose();
  }

  String _toGrams() {
    final amount = double.tryParse(_amount.text);
    return amount == null
        ? ''
        : formatValue(_ingredient.toGrams(amount, _volume), digits: 4);
  }

  void _fromVolume() => setState(() => _grams.text = _toGrams());

  void _fromGrams() {
    final grams = double.tryParse(_grams.text);
    setState(
      () => _amount.text = grams == null
          ? ''
          : formatValue(_ingredient.toVolume(grams, _volume), digits: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    const number = TextInputType.numberWithOptions(decimal: true);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Cups to grams', style: context.text.titleLarge),
          const SizedBox(height: 14),
          DropdownButtonFormField<Ingredient>(
            initialValue: _ingredient,
            decoration: const InputDecoration(labelText: 'Ingredient'),
            items: [
              for (final i in Ingredient.values)
                DropdownMenuItem(value: i, child: Text(i.label)),
            ],
            onChanged: (i) {
              _ingredient = i!;
              _fromVolume();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('kitchen_volume'),
                  controller: _amount,
                  keyboardType: number,
                  onChanged: (_) => _fromVolume(),
                  decoration: InputDecoration(
                    labelText: _volume.name,
                    suffixText: _volume.symbol,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.sync_alt_rounded, size: 20),
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('kitchen_grams'),
                  controller: _grams,
                  keyboardType: number,
                  onChanged: (_) => _fromGrams(),
                  decoration: const InputDecoration(
                    labelText: 'Gram',
                    suffixText: 'g',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ChoiceChips<Unit>(
            values: [
              for (final symbol in const ['cup', 'tbsp', 'tsp', 'fl oz', 'mL'])
                UnitCategory.volume.unit(symbol),
            ],
            selected: _volume,
            labelOf: (u) => u.symbol,
            onSelected: (u) {
              _volume = u;
              _fromVolume();
            },
          ),
        ],
      ),
    );
  }
}

class _Oven extends StatefulWidget {
  const _Oven();

  @override
  State<_Oven> createState() => _OvenState();
}

class _OvenState extends State<_Oven> {
  double _celsius = 180;

  @override
  Widget build(BuildContext context) {
    final oven = ovenSetting(_celsius.round());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Oven', style: context.text.titleLarge),
          const SizedBox(height: 10),
          Row(
            children: [
              _OvenValue('${oven.celsius}°C', 'Oven'),
              _OvenValue('${oven.fan}°C', 'Fan'),
              _OvenValue('${oven.fahrenheit}°F', 'Oven'),
              _OvenValue(oven.gas, 'Gas mark'),
            ],
          ),
          Slider(
            value: _celsius,
            min: 110,
            max: 250,
            divisions: 14,
            onChanged: (v) => setState(() => _celsius = v),
          ),
        ],
      ),
    );
  }
}

class _OvenValue extends StatelessWidget {
  const _OvenValue(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          child: Text(
            value,
            style: context.text.titleLarge?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ),
        Text(label, style: context.text.bodySmall),
      ],
    ),
  );
}
