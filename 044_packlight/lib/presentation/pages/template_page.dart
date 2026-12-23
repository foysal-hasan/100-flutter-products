import 'package:packlight/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';
import '../widgets/item_fields.dart';
import '../widgets/number_sheet.dart';
import 'trip_form_page.dart';

/// Contents of a template; quantities and items can be changed in place.
class TemplatePage extends StatelessWidget {
  const TemplatePage({super.key, required this.templateId});

  final String templateId;

  Future<void> _rename(BuildContext context, PackTemplate template) async {
    final cubit = context.read<TemplateCubit>();
    final name = await context.sheet<String>(
      (_) => TextSheet(title: 'Rename template', initial: template.name),
    );
    if (name != null) await cubit.update(template.copyWith(name: name));
  }

  Future<void> _delete(BuildContext context, PackTemplate template) async {
    final cubit = context.read<TemplateCubit>();
    context
      ..undoable('${template.name} deleted', () => cubit.add(template))
      ..pop<void>();
    await cubit.remove(template.id);
  }

  Future<void> _add(BuildContext context, PackTemplate template) async {
    final cubit = context.read<TemplateCubit>();
    final item = await context.sheet<PackItem>((_) => const _NewItemSheet());
    if (item != null) {
      await cubit.update(template.copyWith(items: [...template.items, item]));
    }
  }

  void _setQuantity(
    BuildContext context,
    PackTemplate template,
    PackItem item,
    int quantity,
  ) {
    final cubit = context.read<TemplateCubit>();
    if (quantity == 0) {
      context.undoable('${item.name} removed', () => cubit.update(template));
    }
    cubit.update(
      template.copyWith(
        items: [
          for (final i in template.items)
            if (i.id != item.id)
              i
            else if (quantity > 0)
              i.copyWith(quantity: quantity),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final template = context.select((TemplateCubit c) => c.byId(templateId));
    if (template == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: Text(template.name),
        actions: [
          IconButton(
            tooltip: 'Rename template',
            onPressed: () => _rename(context, template),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete template',
            onPressed: () => _delete(context, template),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: () =>
                context.push<void>(TripFormPage(template: template)),
            child: const Text('Use for a trip'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            '${template.summary}. ${plural(template.items.length, 'item')}, '
            '${context.unit.large(template.grams)}.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final category in ItemCategory.values)
            if (template.items.any((i) => i.category == category)) ...[
              SectionHeader(
                category.label,
                padding: const EdgeInsets.only(top: 20, bottom: 6),
              ),
              for (final item in template.items.where(
                (i) => i.category == category,
              ))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(category.icon, color: category.color, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: context.text.bodyLarge),
                            Text(
                              context.unit.small(item.totalGrams),
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      QuantityStepper(
                        value: item.quantity,
                        min: 0,
                        max: 30,
                        onChanged: (v) =>
                            _setQuantity(context, template, item, v),
                      ),
                    ],
                  ),
                ),
            ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _add(context, template),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add item'),
          ),
        ],
      ),
    );
  }
}

class _NewItemSheet extends StatefulWidget {
  const _NewItemSheet();

  @override
  State<_NewItemSheet> createState() => _NewItemSheetState();
}

class _NewItemSheetState extends State<_NewItemSheet> {
  final _form = GlobalKey<FormState>();
  late final _fields = ItemFieldsController(
    unit: context.read<PreferencesCubit>().state.unit,
  );

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      PackItem(
        id: newId(),
        name: _fields.name.text.trim(),
        category: _fields.category,
        grams: _fields.grams,
        millilitres: _fields.millilitres,
        restriction: _fields.restriction,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Add to template', style: context.text.titleLarge),
        ItemFields(controller: _fields, onChanged: () => setState(() {})),
        FilledButton(onPressed: _save, child: const Text('Add item')),
      ],
    ),
  );
}
