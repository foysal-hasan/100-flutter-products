import 'package:unitly/core/core.dart';

import '../../domain/kitchen.dart';
import '../../domain/mixed.dart';
import '../../domain/query.dart';
import '../../domain/units.dart';

/// Creates or edits a recipe line by line.
class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({super.key, this.recipe});

  final Recipe? recipe;

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.recipe?.name);
  late int _servings = widget.recipe?.servings ?? 4;
  late bool _usesOven = widget.recipe?.ovenCelsius != null;
  late double _oven = (widget.recipe?.ovenCelsius ?? 180).toDouble();
  late final List<RecipeLine> _lines = [...?widget.recipe?.lines];
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _editLine([int? index]) async {
    final line = await context.sheet<RecipeLine>(
      (_) => _LineForm(line: index == null ? null : _lines[index]),
    );
    if (line == null || !mounted) return;
    setState(() {
      index == null ? _lines.add(line) : _lines[index] = line;
      _error = null;
    });
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_lines.isEmpty) {
      setState(() => _error = 'Add at least one ingredient');
      return;
    }
    final cubit = context.read<CollectionCubit<Recipe>>();
    final recipe = Recipe(
      id: widget.recipe?.id ?? newId(),
      name: _name.text.trim(),
      servings: _servings,
      lines: _lines,
      ovenCelsius: _usesOven ? _oven.round() : null,
    );
    widget.recipe == null ? cubit.add(recipe) : cubit.update(recipe);
    context
      ..pop<void>()
      ..toast('${recipe.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.recipe == null ? 'New recipe' : 'Edit recipe'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save recipe')),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: Validators.required,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text('Servings', style: context.text.titleSmall)),
              QuantityStepper(
                value: _servings,
                onChanged: (v) => setState(() => _servings = v),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Needs the oven'),
            subtitle: _usesOven ? Text('${_oven.round()}°C') : null,
            value: _usesOven,
            onChanged: (v) => setState(() => _usesOven = v),
          ),
          if (_usesOven)
            Slider(
              value: _oven,
              min: 110,
              max: 250,
              divisions: 14,
              onChanged: (v) => setState(() => _oven = v),
            ),
          SectionHeader('Ingredients', actionLabel: 'Add', onAction: _editLine),
          if (_error != null)
            Text(
              _error!,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          if (_lines.isNotEmpty)
            Card(
              child: Column(
                children: [
                  for (final (i, line) in _lines.indexed)
                    ListTile(
                      title: Text(line.name),
                      subtitle: Text(lineAmount(line, 1, RecipeUnits.written)),
                      trailing: IconButton(
                        tooltip: 'Remove ${line.name}',
                        onPressed: () => setState(() => _lines.removeAt(i)),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                      onTap: () => _editLine(i),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _LineForm extends StatefulWidget {
  const _LineForm({this.line});

  final RecipeLine? line;

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  static const _units = [
    '',
    'g',
    'kg',
    'mL',
    'L',
    'cup',
    'tbsp',
    'tsp',
    'oz',
    'lb',
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.line?.name);
  late final _amount = TextEditingController(
    text: widget.line == null
        ? null
        : widget.line!.amount % 1 == 0
        ? '${widget.line!.amount.round()}'
        : (widget.line!.amount * 4) % 1 == 0
        ? fractionText((widget.line!.amount * 4).round(), 4)
        : formatValue(widget.line!.amount),
  );
  late String _unit = widget.line?.unit ?? 'g';
  late Ingredient? _ingredient = widget.line?.ingredient;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      RecipeLine(
        name: _name.text.trim(),
        amount: parseAmount(_amount.text)!,
        unit: _unit,
        ingredient: _unit.isEmpty ? null : _ingredient,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Ingredient', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
          onChanged: (v) {
            final text = v.trim().toLowerCase();
            final known = Ingredient.values
                .where((i) => i.label.toLowerCase() == text)
                .firstOrNull;
            if (known != null) setState(() => _ingredient = known);
          },
        ),
        TextFormField(
          controller: _amount,
          decoration: const InputDecoration(
            labelText: 'Amount',
            hintText: '1 1/2',
          ),
          validator: (v) =>
              (parseAmount(v ?? '') ?? 0) > 0 ? null : 'Enter an amount',
        ),
        ChoiceChips<String>(
          values: _units,
          selected: _unit,
          labelOf: (u) => u.isEmpty ? 'pieces' : u,
          onSelected: (u) => setState(() => _unit = u),
        ),
        if (_unit.isNotEmpty)
          DropdownButtonFormField<Ingredient?>(
            key: ValueKey(_ingredient),
            initialValue: _ingredient,
            decoration: const InputDecoration(
              labelText: 'Weighs like',
              helperText: 'Lets the recipe switch between cups and grams',
            ),
            items: [
              const DropdownMenuItem(child: Text('Not set')),
              for (final i in Ingredient.values)
                DropdownMenuItem(value: i, child: Text(i.label)),
            ],
            onChanged: (i) => _ingredient = i,
          ),
        FilledButton(onPressed: _save, child: const Text('Done')),
      ],
    ),
  );
}
