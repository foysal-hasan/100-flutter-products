import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/food_hub.dart';

/// Search opened from one meal; returns to the day after logging.
class AddToMealPage extends StatelessWidget {
  const AddToMealPage({super.key, required this.meal, required this.date});

  final Meal meal;
  final DateTime date;

  Future<void> _quickAdd(BuildContext context) async {
    final entry = await context.sheet<FoodEntry>(
      (_) => _QuickAddSheet(meal: meal, date: date),
    );
    if (entry == null || !context.mounted) return;
    context
      ..logEntries([
        entry,
      ], '${entry.name} added to ${meal.label.toLowerCase()}')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Add to ${meal.label.toLowerCase()}'),
      actions: [
        TextButton(
          onPressed: () => _quickAdd(context),
          child: const Text('Quick add'),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: FoodHub(date: date, meal: meal, onLogged: () => context.pop<void>()),
  );
}

/// Logs macros without a food, for example from a menu.
class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet({required this.meal, required this.date});

  final Meal meal;
  final DateTime date;

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'Quick add');
  final _protein = TextEditingController(text: '0');
  final _carbs = TextEditingController(text: '0');
  final _fat = TextEditingController(text: '0');

  @override
  void dispose() {
    for (final c in [_name, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  Macros get _macros => Macros(
    protein: double.tryParse(_protein.text) ?? 0,
    carbs: double.tryParse(_carbs.text) ?? 0,
    fat: double.tryParse(_fat.text) ?? 0,
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_macros.calories == 0) {
      context.toast('Enter at least one value');
      return;
    }
    context.pop(
      FoodEntry(
        id: newId(),
        name: _name.text.trim(),
        meal: widget.meal,
        date: widget.date,
        grams: 0,
        macros: _macros,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Quick add', style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'What was it?'),
        ),
        const SizedBox(height: Gap.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            for (final (label, controller) in [
              ('Protein', _protein),
              ('Carbs', _carbs),
              ('Fat', _fat),
            ])
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.number(min: 0, max: 500),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: label,
                    suffixText: 'g',
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        Text(
          context.energy(_macros.calories),
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: _save,
          child: Text('Add to ${widget.meal.label.toLowerCase()}'),
        ),
      ],
    ),
  );
}
