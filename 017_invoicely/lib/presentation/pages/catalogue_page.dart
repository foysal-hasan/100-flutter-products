import 'package:invoicely/core/core.dart';

import '../../domain/document.dart';
import '../books.dart';
import '../widgets/kit.dart';

class CataloguePage extends StatelessWidget {
  const CataloguePage({super.key});

  @override
  Widget build(BuildContext context) {
    void create() => context.sheet<void>((_) => const CatalogueForm());
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_item',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New item'),
      ),
      body: CollectionView<CatalogueItem>(
        empty: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Your catalogue is empty',
          message: 'Save services once and reuse them on every document.',
          actionLabel: 'Add an item',
          onAction: create,
        ),
        builder: (context, items) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            ListCard(
              children: [
                for (final item in [
                  ...items,
                ]..sort((a, b) => a.name.compareTo(b.name)))
                  ListTile(
                    title: Text(item.name),
                    titleTextStyle: context.text.titleSmall,
                    subtitle: Text(item.taxable ? 'Taxed' : 'No tax'),
                    trailing: Text(
                      '${context.money(item.rate)} / ${item.unit}',
                      style: context.text.bodyMedium,
                    ),
                    onTap: () => context.sheet<void>(
                      (_) => CatalogueForm(existing: item),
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

class CatalogueForm extends StatefulWidget {
  const CatalogueForm({super.key, this.existing});

  final CatalogueItem? existing;

  @override
  State<CatalogueForm> createState() => _CatalogueFormState();
}

class _CatalogueFormState extends State<CatalogueForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _unit = TextEditingController(
    text: widget.existing?.unit ?? 'hour',
  );
  late final _rate = TextEditingController(
    text: widget.existing?.rate.toStringAsFixed(2),
  );
  late bool _taxable = widget.existing?.taxable ?? true;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<CatalogueItem>();
    final value = CatalogueItem(
      id: widget.existing?.id ?? newId(),
      name: _name.text.trim(),
      rate: MoneyField.parse(_rate.text),
      unit: _unit.text.trim(),
      taxable: _taxable,
    );
    widget.existing == null ? cubit.add(value) : cubit.update(value);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.existing == null ? 'New item' : 'Edit item',
                style: context.text.headlineSmall,
              ),
            ),
            if (widget.existing case final existing?)
              IconButton(
                tooltip: 'Delete item',
                onPressed: () => context
                  ..pop<void>()
                  ..removeWithUndo(existing, '${existing.name} deleted'),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: Validators.required,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: MoneyField(
                controller: _rate,
                label: 'Price',
                symbol: context.business.symbol,
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: _unit,
                decoration: const InputDecoration(labelText: 'Per'),
                validator: Validators.required,
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _taxable,
          onChanged: (v) => setState(() => _taxable = v),
          title: const Text('Charge tax'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save item')),
      ],
    ),
  );
}
