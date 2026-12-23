import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';

class CupSheet extends StatefulWidget {
  const CupSheet({super.key, this.cup});

  final Cup? cup;

  @override
  State<CupSheet> createState() => _CupSheetState();
}

class _CupSheetState extends State<CupSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.cup?.name);
  late double _ml = (widget.cup?.millilitres ?? 330).toDouble();
  late String _beverage = widget.cup?.beverageId ?? 'water';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cups = context.read<CollectionCubit<Cup>>();
    final cup = Cup(
      id: widget.cup?.id ?? newId(),
      name: _name.text.trim(),
      millilitres: _ml.round(),
      beverageId: _beverage,
    );
    widget.cup == null ? cups.add(cup) : cups.update(cup);
    context.pop<void>();
  }

  void _delete() {
    final cups = context.read<CollectionCubit<Cup>>()..remove(widget.cup!.id);
    context
      ..pop<void>()
      ..undoToast('${widget.cup!.name} removed', () => cups.add(widget.cup!));
  }

  @override
  Widget build(BuildContext context) {
    final choices = [
      for (final b in context.watch<CollectionCubit<Beverage>>().items)
        if (!b.archived || b.id == widget.cup?.beverageId) b,
    ];
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.cup == null ? 'New cup' : 'Edit cup',
                  style: context.text.titleLarge,
                ),
              ),
              if (widget.cup != null)
                IconButton(
                  tooltip: 'Remove cup',
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _name,
            maxLength: 18,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Desk bottle',
              counterText: '',
            ),
          ),
          const SizedBox(height: Gap.md),
          DropdownButtonFormField<String>(
            initialValue: _beverage,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Usually holds'),
            items: [
              for (final b in choices)
                DropdownMenuItem(value: b.id, child: Text(b.name)),
            ],
            onChanged: (v) => setState(() => _beverage = v!),
          ),
          const SizedBox(height: Gap.xl),
          Text(
            context.unit.format(_ml.round()),
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          Slider(
            value: _ml,
            min: 30,
            max: 1500,
            onChanged: (v) => setState(() => _ml = (v / 10).round() * 10),
          ),
          const SizedBox(height: Gap.md),
          FilledButton(onPressed: _save, child: const Text('Save cup')),
        ],
      ),
    );
  }
}
