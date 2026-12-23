import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.product;
  late final _name = TextEditingController(text: _old?.name);
  late final _sku = TextEditingController(text: _old?.sku);
  late final _bin = TextEditingController(text: _old?.bin);
  late final _reorder = TextEditingController(
    text: '${_old?.reorderLevel ?? 10}',
  );
  late final _pack = TextEditingController(text: '${_old?.packSize ?? 1}');
  late final _cost = TextEditingController(text: _old?.cost.toString());
  late final _price = TextEditingController(text: _old?.price.toString());
  late var _category = _old?.category ?? productCategories.first;
  late var _supplierId = _old?.supplierId;

  @override
  void dispose() {
    for (final c in [_name, _sku, _bin, _reorder, _pack, _cost, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateSku(String? value) {
    final missing = Validators.required(value);
    if (missing != null) return missing;
    final taken = context.read<CollectionCubit<Product>>().items.any(
      (p) =>
          p.id != _old?.id &&
          p.sku.toUpperCase() == value!.trim().toUpperCase(),
    );
    return taken ? 'Another item uses this SKU' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Product>>();
    double number(TextEditingController c) =>
        double.parse(c.text.trim().replaceAll(',', ''));
    final product = Product(
      id: _old?.id ?? newId(),
      name: _name.text.trim(),
      sku: _sku.text.trim().toUpperCase(),
      category: _category,
      bin: _bin.text.trim().toUpperCase(),
      stock: _old?.stock ?? const {},
      reorderLevel: int.parse(_reorder.text.trim()),
      cost: number(_cost),
      price: number(_price),
      supplierId: _supplierId,
      packSize: int.parse(_pack.text.trim()),
    );
    _old == null ? cubit.add(product) : cubit.update(product);
    StockDesk.of(
      context,
    ).log('Items', '${_old == null ? 'Added' : 'Edited'} ${product.name}');
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = context.watch<CollectionCubit<Supplier>>().items;
    return FormScaffold(
      title: _old == null ? 'New item' : 'Edit item',
      formKey: _form,
      submitLabel: 'Save item',
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        WrapChips<String>(
          values: productCategories,
          selected: _category,
          labelOf: (c) => c,
          onSelected: (c) => setState(() => _category = c),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _sku,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'SKU'),
                validator: _validateSku,
              ),
            ),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _bin,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Bin',
                  hintText: 'A-01',
                ),
                validator: Validators.required,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: AmountField(controller: _cost, label: 'Unit cost'),
            ),
            Expanded(
              child: AmountField(controller: _price, label: 'Sales price'),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: CountField(controller: _reorder, label: 'Reorder at'),
            ),
            Expanded(
              child: CountField(controller: _pack, label: 'Pack size', min: 1),
            ),
          ],
        ),
        PickerField<String>(
          label: 'Supplier',
          value: _supplierId ?? '',
          options: {'': 'No supplier', for (final s in suppliers) s.id: s.name},
          onChanged: (id) => setState(() => _supplierId = id == '' ? null : id),
        ),
        if (_old == null)
          const Muted('New items start empty. Record a stock-in after saving.'),
      ],
    );
  }
}
