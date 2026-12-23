import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class ItemFormPage extends StatefulWidget {
  const ItemFormPage({super.key, this.item});

  final Item? item;

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.item;
  late final _name = TextEditingController(text: _old?.name);
  late final _price = TextEditingController(
    text: _old == null ? null : (_old.priceCents / 100).toStringAsFixed(2),
  );
  late final _stock = TextEditingController(text: '${_old?.stock ?? 0}');
  late var _category = _old?.category ?? itemCategories.first;
  late var _tracks = _old?.stock != null;
  late var _active = _old?.isActive ?? true;
  late final _groups = {...?_old?.groupIds};

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final order = context.read<CollectionCubit<OptionGroup>>().items;
    ShopDesk.of(context).saveItem(
      Item(
        id: _old?.id ?? newId(),
        name: _name.text.trim(),
        category: _category,
        priceCents: (double.parse(_price.text.replaceAll(',', '')) * 100)
            .round(),
        groupIds: [
          for (final g in order)
            if (_groups.contains(g.id)) g.id,
        ],
        stock: _tracks ? int.parse(_stock.text.trim()) : null,
        isActive: _active,
      ),
    );
    context.pop<void>();
  }

  void _delete() {
    final item = _old!;
    final cubit = context.read<CollectionCubit<Item>>()..remove(item.id);
    final desk = ShopDesk.of(context)..log('Items', 'Deleted ${item.name}');
    context
      ..undoToast('${item.name} deleted', () {
        cubit.add(item);
        desk.log('Items', 'Restored ${item.name}');
      })
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: _old == null ? 'New item' : 'Edit item',
    formKey: _form,
    submitLabel: 'Save item',
    onSubmit: _save,
    actions: [
      if (_old != null)
        IconButton(
          tooltip: 'Delete item',
          onPressed: _delete,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
    ],
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _price,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Price before tax',
          prefixText:
              '${context.watch<PreferencesCubit>().state.currency.symbol} ',
        ),
        validator: Validators.number(min: 0.01, max: 10000),
      ),
      WrapChips<String>(
        values: itemCategories,
        selected: _category,
        labelOf: (c) => c,
        onSelected: (c) => setState(() => _category = c),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Options', style: context.text.titleMedium),
          const Muted('Asked each time the item is sold.'),
          for (final g in context.watch<CollectionCubit<OptionGroup>>().items)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _groups.contains(g.id),
              title: Text(g.name),
              subtitle: Text(g.options.map((o) => o.name).join(', ')),
              onChanged: (v) => setState(
                () => v ?? false ? _groups.add(g.id) : _groups.remove(g.id),
              ),
            ),
        ],
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Count stock'),
        subtitle: const Text('Stops selling at zero'),
        value: _tracks,
        onChanged: (v) => setState(() => _tracks = v),
      ),
      if (_tracks) CountField(controller: _stock, label: 'Units in stock'),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Show on the register'),
        value: _active,
        onChanged: (v) => setState(() => _active = v),
      ),
    ],
  );
}
