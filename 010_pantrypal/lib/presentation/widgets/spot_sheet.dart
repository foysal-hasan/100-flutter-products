import 'package:pantrypal/core/core.dart';

import '../../domain/storage_spot.dart';

/// Creates a storage place, or edits [existing].
class SpotSheet extends StatefulWidget {
  const SpotSheet({super.key, this.existing});

  final StorageSpot? existing;

  @override
  State<SpotSheet> createState() => _SpotSheetState();
}

class _SpotSheetState extends State<SpotSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late SpotKind _kind = widget.existing?.kind ?? SpotKind.cupboard;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<StorageSpot>>();
    final spot = StorageSpot(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      kind: _kind,
    );
    widget.existing == null ? cubit.add(spot) : cubit.update(spot);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        Text(
          widget.existing == null ? 'New storage place' : 'Edit place',
          style: context.text.headlineSmall,
        ),
        TextFormField(
          controller: _name,
          autofocus: true,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Garage fridge',
          ),
        ),
        ChoiceChips<SpotKind>(
          values: SpotKind.values,
          selected: _kind,
          labelOf: (k) => k.label,
          onSelected: (k) => setState(() => _kind = k),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _save, child: const Text('Save')),
        ),
      ],
    ),
  );
}
