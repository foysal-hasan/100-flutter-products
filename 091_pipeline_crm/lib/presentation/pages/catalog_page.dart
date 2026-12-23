import 'package:pipeline_crm/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/quote.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/deal_card.dart';
import '../widgets/form_fields.dart';

/// Price list behind the quote builder. Managers edit, others read.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final canEdit = context.access.isManager;
    return Scaffold(
      appBar: AppBar(title: const Text('Price list')),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              heroTag: 'new_item',
              onPressed: () => context.push<void>(const CatalogFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Item'),
            )
          : null,
      body: CollectionView<CatalogItem>(
        builder: (context, items) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            Text(
              canEdit
                  ? 'Price changes apply to new quotes only.'
                  : 'Only sales managers can change prices.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            RowGroup(
              children: [
                for (final item in items)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    enabled: item.isActive || canEdit,
                    onTap: canEdit
                        ? () => context.push<void>(CatalogFormPage(item: item))
                        : null,
                    title: Text(item.name, style: context.text.titleSmall),
                    subtitle: Text(
                      item.isActive
                          ? 'per ${item.unit}'
                          : 'Hidden from new quotes',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    trailing: Text(
                      context.cents(item.priceCents),
                      style: context.text.titleSmall?.copyWith(
                        color: item.isActive
                            ? null
                            : context.colors.onSurfaceVariant,
                      ),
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

class CatalogFormPage extends StatefulWidget {
  const CatalogFormPage({super.key, this.item});

  final CatalogItem? item;

  @override
  State<CatalogFormPage> createState() => _CatalogFormPageState();
}

class _CatalogFormPageState extends State<CatalogFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _unit = TextEditingController(text: widget.item?.unit);
  late final _price = TextEditingController(
    text: widget.item == null
        ? null
        : (widget.item!.priceCents / 100).toStringAsFixed(2),
  );
  late var _active = widget.item?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<CatalogItem>>();
    final item = CatalogItem(
      id: widget.item?.id ?? newId(),
      name: _name.text.trim(),
      unit: _unit.text.trim(),
      priceCents: (double.parse(_price.text.replaceAll(',', '')) * 100).round(),
      isActive: _active,
    );
    widget.item == null ? cubit.add(item) : cubit.update(item);
    SalesDesk.of(context).log(
      AuditKind.quote,
      '${widget.item == null ? 'Added' : 'Updated'} ${item.name} on the price list',
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.item == null ? 'New item' : 'Edit item',
    formKey: _form,
    submitLabel: 'Save item',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Item name'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _unit,
        decoration: const InputDecoration(
          labelText: 'Unit',
          hintText: 'seat / year',
        ),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _price,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Price'),
        validator: Validators.number(min: 0.01, max: 1e7),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Available for new quotes'),
        value: _active,
        onChanged: (v) => setState(() => _active = v),
      ),
    ],
  );
}
