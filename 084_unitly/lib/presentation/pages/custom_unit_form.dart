import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/records.dart';
import '../../domain/units.dart';
import '../widgets/category_style.dart';

class CustomUnitFormPage extends StatefulWidget {
  const CustomUnitFormPage({super.key, this.unit});

  final CustomUnit? unit;

  @override
  State<CustomUnitFormPage> createState() => _CustomUnitFormPageState();
}

class _CustomUnitFormPageState extends State<CustomUnitFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.unit?.name);
  late final _symbol = TextEditingController(text: widget.unit?.symbol);
  late final _amount = TextEditingController(
    text: widget.unit == null ? null : formatValue(widget.unit!.amount),
  );
  late UnitCategory _category = widget.unit?.category ?? UnitCategory.length;
  late String _of = widget.unit?.of ?? _category.units.first.symbol;

  @override
  void dispose() {
    _name.dispose();
    _symbol.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<CustomUnit>>();
    final unit = CustomUnit(
      id: widget.unit?.id ?? newId(),
      category: _category,
      name: _name.text.trim(),
      symbol: _symbol.text.trim(),
      amount: double.parse(_amount.text.trim().replaceAll(',', '')),
      of: _of,
    );
    widget.unit == null ? cubit.add(unit) : cubit.update(unit);
    context
      ..pop<void>()
      ..toast('${unit.name} saved');
  }

  /// Where the unit is used, or null when it can go.
  String? _usedIn(CustomUnit unit) {
    final project = context
        .read<CollectionCubit<Project>>()
        .items
        .where(
          (p) =>
              p.category == unit.category &&
              (p.target == unit.symbol ||
                  p.items.any((i) => i.unit == unit.symbol)),
        )
        .firstOrNull;
    if (project != null) return project.name;
    final isFavourite = context.read<CollectionCubit<Favourite>>().items.any(
      (f) =>
          f.category == unit.category &&
          (f.from == unit.symbol || f.to == unit.symbol),
    );
    return isFavourite ? 'your favourites' : null;
  }

  void _delete(CustomUnit unit) {
    final usedIn = _usedIn(unit);
    if (usedIn != null) {
      context.toast('Still used in $usedIn');
      return;
    }
    final cubit = context.read<CollectionCubit<CustomUnit>>()..remove(unit.id);
    context.showUndo('${unit.name} deleted', () => cubit.add(unit));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final catalog = Catalog(
      context.watch<CollectionCubit<CustomUnit>>().items.where(
        (u) => u.id != unit?.id,
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(unit == null ? 'New unit' : 'Edit unit'),
        actions: [
          if (unit != null)
            IconButton(
              tooltip: 'Delete unit',
              onPressed: () => _delete(unit),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save unit')),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Box of tiles',
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _symbol,
              // Records refer to units by symbol, so it stays fixed.
              enabled: unit == null,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Short form',
                hintText: 'box',
                helperText: unit == null
                    ? null
                    : 'Cannot change after the unit is created',
              ),
              validator: unit != null
                  ? null
                  : (v) => symbolError(v ?? '', _category, catalog),
            ),
            if (unit == null) ...[
              const SectionHeader('What does it measure?'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in UnitCategory.values.where(
                    (c) => c.acceptsCustom,
                  ))
                    ChoiceChip(
                      label: Text(
                        category.label,
                        style: TextStyle(
                          color: category == _category
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: category == _category,
                      onSelected: (_) => setState(() {
                        _category = category;
                        _of = category.units.first.symbol;
                      }),
                    ),
                ],
              ),
            ],
            const SectionHeader('One of these equals'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Amount'),
                    validator: (v) =>
                        Validators.number()(v) ??
                        (num.parse(v!.trim().replaceAll(',', '')) <= 0
                            ? 'Must be above 0'
                            : null),
                  ),
                ),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(_category),
                    initialValue: _of,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: [
                      for (final u in _category.units)
                        DropdownMenuItem(
                          value: u.symbol,
                          child: Text(u.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => _of = v!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
