import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/macro_style.dart';

class FoodFormPage extends StatefulWidget {
  const FoodFormPage({super.key, this.food, this.name});

  /// Food to edit, or null to create one.
  final Food? food;

  /// Prefilled name of a new food.
  final String? name;

  @override
  State<FoodFormPage> createState() => _FoodFormPageState();
}

class _FoodFormPageState extends State<FoodFormPage> {
  final _form = GlobalKey<FormState>();
  late final Macros? _initial = widget.food?.per100g;
  late final _name = TextEditingController(
    text: widget.food?.name ?? widget.name,
  );
  late final _serving = _number(widget.food?.servingGrams.toDouble() ?? 100);
  late final _protein = _number(_initial?.protein);
  late final _carbs = _number(_initial?.carbs);
  late final _fat = _number(_initial?.fat);
  late final _fiber = _number(_initial?.fiber ?? 0);
  late final _sugar = _number(_initial?.sugar ?? 0);
  late final _sodium = _number(_initial?.sodium ?? 0);

  static TextEditingController _number(double? value) => TextEditingController(
    text: value == null
        ? ''
        : value % 1 == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1),
  );

  @override
  void dispose() {
    for (final controller in [
      _name,
      _serving,
      _protein,
      _carbs,
      _fat,
      _fiber,
      _sugar,
      _sodium,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Macros get _macros {
    double read(TextEditingController c) => double.tryParse(c.text) ?? 0;
    return Macros(
      protein: read(_protein),
      carbs: read(_carbs),
      fat: read(_fat),
      fiber: read(_fiber),
      sugar: read(_sugar),
      sodium: read(_sodium),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final problem = _macros.problemPer100g;
    if (problem != null) {
      context.toast(problem);
      return;
    }
    final foods = context.read<CollectionCubit<Food>>();
    final food = Food(
      id: widget.food?.id ?? newId(),
      name: _name.text.trim(),
      category: Food.customCategory,
      servingGrams: double.parse(_serving.text).round(),
      per100g: _macros,
      custom: true,
      favorite: widget.food?.favorite ?? false,
    );
    widget.food == null ? foods.add(food) : foods.update(food);
    context
      ..pop<void>()
      ..toast('${food.name} saved');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.food == null ? 'New food' : 'Edit food')),
    body: Form(
      key: _form,
      onChanged: () => setState(() {}),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: Validators.required,
          ),
          const SizedBox(height: Gap.md),
          _NumberField(_serving, 'Serving size', max: 1000, min: 1),
          const SectionHeader('Per 100 g'),
          Row(
            spacing: Gap.md,
            children: [
              Text(
                context.energy(_macros.calories),
                style: context.text.titleLarge,
              ),
              Expanded(child: MacroBar(_macros)),
            ],
          ),
          const SizedBox(height: Gap.lg),
          _Pair(_NumberField(_protein, 'Protein'), _NumberField(_fat, 'Fat')),
          _Pair(
            _NumberField(_carbs, 'Carbs'),
            _NumberField(_sugar, 'of which sugar'),
          ),
          _Pair(
            _NumberField(_fiber, 'Fibre'),
            _NumberField(_sodium, 'Sodium', unit: 'mg', max: 40000),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: FilledButton(onPressed: _save, child: const Text('Save food')),
    ),
  );
}

class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    ),
  );
}

class _NumberField extends StatelessWidget {
  const _NumberField(
    this.controller,
    this.label, {
    this.unit = 'g',
    this.min = 0,
    this.max = 100,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, suffixText: unit),
    validator: Validators.number(min: min, max: max),
  );
}
