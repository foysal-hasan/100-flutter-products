import 'package:pipeline_crm/core/core.dart';

import '../../domain/quote.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/deal_card.dart';
import '../widgets/form_fields.dart';
import '../widgets/quote_totals.dart';
import 'quote_page.dart';
import '../widgets/tone_pill.dart';

/// Creates a quote for [dealId], or edits a draft.
class QuoteBuilderPage extends StatefulWidget {
  const QuoteBuilderPage({super.key, required this.dealId, this.quote});

  final String dealId;
  final Quote? quote;

  @override
  State<QuoteBuilderPage> createState() => _QuoteBuilderPageState();
}

class _QuoteBuilderPageState extends State<QuoteBuilderPage> {
  late var _quote = widget.quote ?? _blank();

  Quote _blank() {
    final now = DateTime.now();
    final days = context.read<PreferencesCubit>().state.quoteValidity;
    return Quote(
      id: newId(),
      number: nextQuoteNumber(context.read<CollectionCubit<Quote>>().items),
      dealId: widget.dealId,
      lines: const [],
      createdAt: now,
      validUntil: DateTime(now.year, now.month, now.day + days, 12),
    );
  }

  Future<void> _addItem() async {
    final item = await context.sheet<CatalogItem>(
      (_) => _CatalogPicker({for (final l in _quote.lines) l.itemId}),
    );
    if (item == null || !mounted) return;
    setState(
      () => _quote = _quote.copyWith(
        lines: [
          ..._quote.lines,
          QuoteLine(
            itemId: item.id,
            name: item.name,
            unit: item.unit,
            priceCents: item.priceCents,
          ),
        ],
      ),
    );
  }

  void _setQuantity(QuoteLine line, int quantity) => setState(
    () => _quote = _quote.copyWith(
      lines: [
        for (final l in _quote.lines)
          if (l.itemId != line.itemId)
            l
          else if (quantity > 0)
            l.withQuantity(quantity),
      ],
    ),
  );

  Future<void> _save() async {
    final desk = SalesDesk.of(context);
    final navigator = Navigator.of(context);
    await desk.saveQuote(_quote);
    if (!mounted) return;
    if (widget.quote != null) {
      navigator.pop();
    } else {
      navigator.pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => QuotePage(quoteId: _quote.id)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_quote.number)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        SectionHeader(
          'Items',
          actionLabel: 'Add item',
          onAction: _addItem,
          padding: const EdgeInsets.only(top: 8, bottom: 10),
        ),
        if (_quote.lines.isEmpty)
          AppCard(
            onTap: _addItem,
            child: const Row(
              spacing: 12,
              children: [
                Icon(Icons.playlist_add_rounded),
                Expanded(
                  child: Text('Pick the first item from the price list'),
                ),
              ],
            ),
          )
        else
          RowGroup(
            children: [
              for (final line in _quote.lines)
                _LineEditor(line, onQuantity: (q) => _setQuantity(line, q)),
            ],
          ),
        const SectionHeader('Discount'),
        WrapChips<double>(
          values: const [0, 5, 8, 10, 15, 18, 20, 25],
          selected: _quote.discount,
          labelOf: (d) => d == 0 ? 'None' : '${d.toStringAsFixed(0)}%',
          onSelected: (d) =>
              setState(() => _quote = _quote.copyWith(discount: d)),
        ),
        if (_quote.needsApproval) ...[
          const SizedBox(height: 10),
          const TonePill(
            'Above 15%: a manager has to approve',
            icon: Icons.gavel_rounded,
            color: Color(0xFFD97706),
          ),
        ],
        const SectionHeader('Tax'),
        WrapChips<double>(
          values: const [0, 5, 7.5, 10, 20],
          selected: _quote.tax,
          labelOf: (t) => t == 0 ? 'Exempt' : '$t%'.replaceAll('.0%', '%'),
          onSelected: (t) => setState(() => _quote = _quote.copyWith(tax: t)),
        ),
        const SizedBox(height: 20),
        DateField(
          label: 'Valid until',
          value: _quote.validUntil,
          onChanged: (d) =>
              setState(() => _quote = _quote.copyWith(validUntil: d)),
        ),
        const SizedBox(height: 20),
        QuoteTotals(_quote),
      ],
    ),
    bottomNavigationBar: BottomBar(
      child: FilledButton(
        onPressed: _quote.lines.isEmpty ? null : _save,
        child: Text('Save draft · ${context.cents(_quote.totalCents)}'),
      ),
    ),
  );
}

class _LineEditor extends StatelessWidget {
  const _LineEditor(this.line, {required this.onQuantity});

  final QuoteLine line;
  final ValueChanged<int> onQuantity;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(line.name, style: context.text.titleSmall)),
            Text(
              context.cents(line.totalCents),
              style: context.text.titleSmall,
            ),
            const SizedBox(width: 4),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '${context.cents(line.priceCents)} per ${line.unit}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Remove ${line.name}',
              onPressed: () => onQuantity(0),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
            ),
            SizedBox(
              width: 72,
              child: TextFormField(
                key: ValueKey(line.itemId),
                initialValue: '${line.quantity}',
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (text) {
                  final quantity = int.tryParse(text);
                  if (quantity != null && quantity > 0 && quantity < 100000) {
                    onQuantity(quantity);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _CatalogPicker extends StatelessWidget {
  const _CatalogPicker(this.chosen);

  final Set<String> chosen;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<CollectionCubit<CatalogItem>>().items.where(
      (i) => i.isActive && !chosen.contains(i.id),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Price list', style: context.text.titleLarge),
        const SizedBox(height: 8),
        if (items.isEmpty) const Text('Every active item is on the quote.'),
        for (final item in items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.name),
            subtitle: Text('per ${item.unit}'),
            trailing: Text(
              context.cents(item.priceCents),
              style: context.text.titleSmall,
            ),
            onTap: () => context.pop(item),
          ),
      ],
    );
  }
}
