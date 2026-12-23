import 'package:campnest/core/core.dart';

import '../../domain/packing.dart';
import 'bits.dart';

class MealSheet extends StatefulWidget {
  const MealSheet({
    super.key,
    required this.bookingId,
    required this.day,
    required this.slot,
    this.existing,
  });

  final String bookingId;
  final int day;
  final MealSlot slot;
  final Meal? existing;

  @override
  State<MealSheet> createState() => _MealSheetState();
}

class _MealSheetState extends State<MealSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _ingredients = TextEditingController(
    text: widget.existing?.ingredients.join(', '),
  );

  @override
  void dispose() {
    _name.dispose();
    _ingredients.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Meal>>();
    final meal = Meal(
      id: widget.existing?.id ?? newId(),
      bookingId: widget.bookingId,
      day: widget.day,
      slot: widget.slot,
      name: _name.text.trim(),
      ingredients: [
        for (final i in _ingredients.text.split(RegExp('[,\n]')))
          if (i.trim().isNotEmpty) i.trim(),
      ],
    );
    widget.existing == null ? cubit.add(meal) : cubit.update(meal);
    context.pop<void>();
  }

  void _remove(Meal meal) {
    final cubit = context.read<CollectionCubit<Meal>>()..remove(meal.id);
    showUndo(context, '${meal.name} removed', () => cubit.add(meal));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.lg,
        children: [
          Text(
            existing == null ? 'Plan ${widget.slot.name}' : 'Edit meal',
            style: context.text.titleLarge,
          ),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Meal'),
          ),
          TextFormField(
            controller: _ingredients,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Ingredients',
              helperText: 'Separate with commas',
            ),
          ),
          FilledButton(onPressed: _save, child: const Text('Save meal')),
          if (existing != null)
            TextButton(
              onPressed: () => _remove(existing),
              child: Text(
                'Remove meal',
                style: TextStyle(color: context.colors.error),
              ),
            ),
        ],
      ),
    );
  }
}
