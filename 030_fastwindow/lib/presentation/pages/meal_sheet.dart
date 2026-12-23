import 'package:fastwindow/core/core.dart';

import '../../domain/intake.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/meal_tile.dart';

/// Adds a meal on [day], or edits [meal].
class MealSheet extends StatefulWidget {
  const MealSheet({super.key, this.meal, this.day});

  final Meal? meal;
  final DateTime? day;

  @override
  State<MealSheet> createState() => _MealSheetState();
}

class _MealSheetState extends State<MealSheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.meal?.title);
  late final _note = TextEditingController(text: widget.meal?.note);
  late MealKind _kind = widget.meal?.kind ?? MealKind.meal;
  late DateTime _at = widget.meal?.at ?? _defaultTime();

  DateTime _defaultTime() {
    final now = DateTime.now();
    final day = widget.day ?? now;
    return day.isSameDay(now)
        ? now
        : DateTime(day.year, day.month, day.day, 13);
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final meal = Meal(
      id: widget.meal?.id ?? newId(),
      at: _at,
      kind: _kind,
      title: _title.text.trim(),
      note: _note.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Meal>>();
    context.pop<void>();
    await (widget.meal == null ? cubit.add(meal) : cubit.update(meal));
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            meal == null ? 'Add a meal' : 'Edit meal',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 16),
          WrapChoice<MealKind>(
            values: MealKind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            iconOf: mealIcon,
            onSelected: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _title,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'What was it?'),
          ),
          const SizedBox(height: 14),
          DateTimeField(
            label: 'When',
            value: _at,
            lastDate: DateTime.now(),
            onChanged: (at) => setState(() => _at = at),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _save, child: const Text('Save meal')),
          if (meal != null)
            TextButton(
              onPressed: () => context
                ..removeWithUndo<Meal>(meal, '${meal.title} deleted')
                ..pop<void>(),
              child: const Text('Delete meal'),
            ),
        ],
      ),
    );
  }
}
