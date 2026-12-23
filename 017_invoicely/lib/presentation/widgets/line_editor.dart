import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/document.dart';
import '../books.dart';
import 'kit.dart';
import 'totals_draft.dart';

export 'totals_draft.dart';

class ClientPicker extends StatelessWidget {
  const ClientPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.optional = false,
    this.label = 'Client',
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool optional;
  final String label;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey('client_$value'),
    initialValue: context.watchClient(value)?.id,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    validator: optional ? null : Validators.required,
    items: [
      if (optional)
        const DropdownMenuItem(value: null, child: Text('No client')),
      for (final c in context.watchAll<Client>())
        DropdownMenuItem(
          value: c.id,
          child: Text(c.company, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: onChanged,
  );
}

class LineItemsEditor extends StatelessWidget {
  const LineItemsEditor({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final TotalsDraft draft;

  /// Called after any edit so the page can refresh its totals.
  final VoidCallback onChanged;

  Future<void> _pick(BuildContext context) async {
    final item = await context.sheet<CatalogueItem>(
      (_) => const _CataloguePicker(),
    );
    if (item == null) return;
    draft.addItem(item.toLine());
    onChanged();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      for (final (i, line) in draft.lines.indexed)
        _LineCard(
          key: ObjectKey(line),
          index: i,
          line: line,
          onChanged: onChanged,
          onRemove: draft.lines.length == 1
              ? null
              : () {
                  draft.lines.remove(line);
                  line.dispose();
                  onChanged();
                },
        ),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                draft.lines.add(LineDraft());
                onChanged();
              },
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Add line'),
            ),
          ),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pick(context),
              icon: const Icon(Icons.inventory_2_outlined, size: 20),
              label: const Text('Catalogue'),
            ),
          ),
        ],
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          for (final (label, field) in [
            ('Discount', draft.discount),
            ('Tax', draft.tax),
          ])
            Expanded(
              child: TextFormField(
                controller: field,
                onChanged: (_) => onChanged(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validators.number(min: 0, max: 100),
                decoration: InputDecoration(labelText: label, suffixText: '%'),
              ),
            ),
        ],
      ),
    ],
  );
}

class _LineCard extends StatelessWidget {
  const _LineCard({
    super.key,
    required this.index,
    required this.line,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final LineDraft line;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
    child: Column(
      spacing: 10,
      children: [
        TextFormField(
          key: ValueKey('line_name_$index'),
          controller: line.description,
          onChanged: (_) => onChanged(),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Description'),
          validator: Validators.required,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: line.quantity,
                onChanged: (_) => onChanged(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Quantity'),
                validator: Validators.number(min: 0.01, max: 100000),
              ),
            ),
            Expanded(
              flex: 3,
              child: MoneyField(
                fieldKey: ValueKey('line_rate_$index'),
                controller: line.rate,
                label: 'Rate',
                symbol: context.business.symbol,
                onChanged: (_) => onChanged(),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Checkbox(
              value: line.taxable,
              onChanged: (v) {
                line.taxable = v ?? true;
                onChanged();
              },
            ),
            const Text('Taxed'),
            const Spacer(),
            Text(
              context.money(line.value.total),
              style: context.text.titleSmall,
            ),
            IconButton(
              tooltip: 'Remove line',
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ],
    ),
  );
}

class _CataloguePicker extends StatelessWidget {
  const _CataloguePicker();

  @override
  Widget build(BuildContext context) {
    final items = context.watchAll<CatalogueItem>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Add from catalogue', style: context.text.headlineSmall),
        if (items.isEmpty)
          const Text('Your catalogue is empty. Fill it from settings.')
        else
          ListCard(
            children: [
              for (final item in items)
                ListTile(
                  title: Text(item.name),
                  titleTextStyle: context.text.titleSmall,
                  trailing: Text('${context.money(item.rate)} / ${item.unit}'),
                  onTap: () => context.pop(item),
                ),
            ],
          ),
      ],
    );
  }
}

/// Total shown above the save button of an editor.
class DraftTotal extends StatelessWidget {
  const DraftTotal(this.totals, {super.key});

  final Totals totals;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          'Total incl. ${context.money(totals.tax)} tax',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      Text(context.money(totals.total), style: context.text.titleLarge),
    ],
  );
}
