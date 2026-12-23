import 'package:pantrypal/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/clock.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_spot.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/art_picker.dart';
import '../widgets/counter_row.dart';
import 'item_page.dart';

/// Creates a product, optionally from a catalogue [product], or edits
/// [existing]. Stock is only entered when creating.
class ItemFormPage extends StatefulWidget {
  const ItemFormPage({super.key, this.existing, this.product, this.name = ''});

  final PantryItem? existing;
  final Product? product;
  final String name;

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.existing?.name ?? widget.product?.name ?? widget.name,
  );
  late final _unit = TextEditingController(
    text: widget.existing?.unit ?? widget.product?.unit ?? 'pcs',
  );
  late final _price = TextEditingController(
    text: switch (widget.existing?.price ?? widget.product?.price) {
      final cents? => (cents / 100).toStringAsFixed(2),
      null => null,
    },
  );
  late final _shelfDays = TextEditingController(
    text: '${widget.existing?.shelfDays ?? widget.product?.shelfDays ?? 14}',
  );
  late final _openDays = TextEditingController(
    text: (widget.existing?.openDays ?? widget.product?.openDays)?.toString(),
  );
  late final _note = TextEditingController(text: widget.existing?.note);
  late String _art = widget.existing?.art ?? widget.product?.art ?? 'pack';
  late FoodGroup _group =
      widget.existing?.group ?? widget.product?.group ?? FoodGroup.dryGoods;
  late int _minimum = widget.existing?.minimum ?? 1;
  late int _target = widget.existing?.target ?? 2;
  int _quantity = 1;
  String? _spotId;

  @override
  void initState() {
    super.initState();
    final spots = context.read<CollectionCubit<StorageSpot>>().items;
    _spotId =
        widget.existing?.spotId ??
        spots.where((s) => s.kind == widget.product?.kind).firstOrNull?.id ??
        spots.firstOrNull?.id;
  }

  @override
  void dispose() {
    for (final c in [_name, _unit, _price, _shelfDays, _openDays, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _uniqueName(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final taken = context.read<CollectionCubit<PantryItem>>().items.any(
      (i) => i.id != widget.existing?.id && i.name.toLowerCase() == name,
    );
    return taken ? 'You already have this, add stock instead' : null;
  }

  static String? _days(String? value) =>
      int.tryParse(value?.trim() ?? '') == null
      ? 'Whole days'
      : Validators.number(min: 1, max: 5000)(value);

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<PantryItem>>();
    final events = context.read<CollectionCubit<PantryEvent>>();
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    final now = Clock.now();
    final shelfDays = int.parse(_shelfDays.text.trim());
    final item = PantryItem(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      group: _group,
      art: _art,
      spotId: _spotId ?? '',
      unit: _unit.text.trim(),
      minimum: _minimum,
      target: _target,
      shelfDays: shelfDays,
      openDays: int.tryParse(_openDays.text.trim()),
      price:
          ((double.tryParse(_price.text.trim().replaceAll(',', '.')) ?? 0) *
                  100)
              .round(),
      note: _note.text.trim(),
      batches:
          existing?.batches ??
          [
            if (_quantity > 0)
              Batch(
                id: newId(),
                quantity: _quantity,
                addedOn: now.dateOnly,
                expiresOn: DateTime(now.year, now.month, now.day + shelfDays),
              ),
          ],
    );
    if (existing != null) {
      navigator.pop();
      await cubit.update(item);
      return;
    }
    final event = context.eventFor(item, EventKind.bought, _quantity);
    final saving = cubit.add(item);
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => ItemPage(id: item.id)),
      (route) => route.isFirst,
    );
    if (await saving && _quantity > 0) await events.add(event);
  }

  @override
  Widget build(BuildContext context) {
    final spots = context.watch<CollectionCubit<StorageSpot>>().items;
    final currency = context.select((PreferencesCubit c) => c.state.currency);
    final isNew = widget.existing == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'New product' : 'Edit product'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              ArtPicker(
                selected: _art,
                onSelected: (v) => setState(() => _art = v),
              ),
              TextFormField(
                controller: _name,
                validator: _uniqueName,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              if (isNew)
                CounterRow(
                  title: 'How many now?',
                  value: _quantity,
                  onChanged: (v) => setState(() => _quantity = v),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _unit,
                      validator: Validators.required,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        hintText: 'bottles',
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? null
                          : Validators.number(min: 0)(v?.replaceAll(',', '.')),
                      decoration: InputDecoration(
                        labelText: 'Price each',
                        prefixText: '$currency ',
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _shelfDays,
                      keyboardType: TextInputType.number,
                      validator: _days,
                      decoration: const InputDecoration(
                        labelText: 'Keeps for',
                        suffixText: 'days',
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _openDays,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? null : _days(v),
                      decoration: const InputDecoration(
                        labelText: 'Once opened',
                        suffixText: 'days',
                      ),
                    ),
                  ),
                ],
              ),
              DropdownButtonFormField<FoodGroup>(
                initialValue: _group,
                onChanged: (v) => setState(() => _group = v!),
                decoration: const InputDecoration(labelText: 'Aisle'),
                items: [
                  for (final group in FoodGroup.values)
                    DropdownMenuItem(value: group, child: Text(group.label)),
                ],
              ),
              Text('Stored in', style: context.text.titleSmall),
              ChoiceChips<StorageSpot>(
                values: spots,
                selected:
                    spots.where((s) => s.id == _spotId).firstOrNull ??
                    spots.first,
                labelOf: (s) => s.name,
                onSelected: (s) => setState(() => _spotId = s.id),
              ),
              CounterRow(
                title: 'Buy again when down to',
                value: _minimum,
                onChanged: (v) => setState(() {
                  _minimum = v;
                  if (_target <= v) _target = v + 1;
                }),
              ),
              CounterRow(
                title: 'Then stock up to',
                value: _target,
                min: _minimum + 1,
                onChanged: (v) => setState(() => _target = v),
              ),
              TextFormField(
                controller: _note,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isNew ? 'Add to pantry' : 'Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
