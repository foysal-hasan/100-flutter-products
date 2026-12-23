import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/ticket_parts.dart';
import '../widgets/tone_pill.dart';
import 'item_form_page.dart';
import 'option_groups_page.dart';

enum _Filter {
  all('All'),
  low('Low'),
  soldOut('Sold out'),
  hidden('Hidden');

  const _Filter(this.label);

  final String label;

  bool accepts(Item i) => switch (this) {
    all => true,
    low => i.isActive && i.isLow && !i.isSoldOut,
    soldOut => i.isActive && i.isSoldOut,
    hidden => !i.isActive,
  };
}

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key});

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  final _search = TextEditingController();
  var _query = '';
  var _filter = _Filter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isManager = context.role.isManager;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          IconButton(
            tooltip: 'Options',
            onPressed: () => context.push<void>(const OptionGroupsPage()),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: isManager
          ? FloatingActionButton.extended(
              heroTag: 'new_item',
              onPressed: () => context.push<void>(const ItemFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Item'),
            )
          : null,
      body: CollectionView<Item>(
        builder: (context, items) {
          final visible = items
              .where(
                (i) =>
                    _filter.accepts(i) && i.name.toLowerCase().contains(_query),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              SearchField(
                controller: _search,
                hint: 'Item name',
                onChanged: (q) =>
                    setState(() => _query = q.trim().toLowerCase()),
              ),
              const SizedBox(height: 10),
              ChoiceChips<_Filter>(
                values: _Filter.values,
                selected: _filter,
                labelOf: (f) => '${f.label} ${items.where(f.accepts).length}',
                onSelected: (f) => setState(() => _filter = f),
              ),
              if (visible.isEmpty)
                EmptyState(
                  icon: Icons.sell_outlined,
                  title: 'No items here',
                  actionLabel: 'Show all',
                  onAction: () {
                    _search.clear();
                    setState(() {
                      _query = '';
                      _filter = _Filter.all;
                    });
                  },
                ),
              for (final category in itemCategories)
                if (visible.where((i) => i.category == category).toList()
                    case final group when group.isNotEmpty) ...[
                  SectionHeader('$category (${group.length})'),
                  RowGroup(
                    children: [
                      for (final i in group) _ItemRow(i, canEdit: isManager),
                    ],
                  ),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(this.item, {required this.canEdit});

  final Item item;
  final bool canEdit;

  @override
  Widget build(BuildContext context) => InfoTile(
    onTap: canEdit
        ? () => context.push<void>(ItemFormPage(item: item))
        : item.stock == null
        ? null
        : () => context.sheet<void>((_) => RestockSheet(item)),
    leading: IconTile(itemIcon(item.category), color: itemColor(item.category)),
    title: item.name,
    subtitle: item.stock == null
        ? 'Stock not counted'
        : item.isSoldOut
        ? 'Sold out'
        : '${item.stock} in stock',
    subtitleColor: item.isActive && item.isLow
        ? item.isSoldOut
              ? context.colors.error
              : const Color(0xFFD97706)
        : null,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (!item.isActive) const TonePill('Hidden', color: Color(0xFF64748B)),
        Text(context.money(item.priceCents), style: context.text.titleSmall),
        if (item.stock != null)
          IconButton(
            tooltip: 'Restock ${item.name}',
            visualDensity: VisualDensity.compact,
            onPressed: () => context.sheet<void>((_) => RestockSheet(item)),
            icon: const Icon(Icons.add_box_outlined),
          ),
      ],
    ),
  );
}

/// Adds a delivery or batch to the stock.
class RestockSheet extends StatefulWidget {
  const RestockSheet(this.item, {super.key});

  final Item item;

  @override
  State<RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends State<RestockSheet> {
  var _units = 10;

  @override
  Widget build(BuildContext context) {
    final stock = widget.item.stock ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text('Restock ${widget.item.name}', style: context.text.titleLarge),
        Row(
          children: [
            Expanded(child: Muted('$stock now, ${stock + _units} after')),
            QuantityStepper(
              value: _units,
              max: 500,
              onChanged: (u) => setState(() => _units = u),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            for (final units in [6, 12, 24, 48])
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => setState(() => _units = units),
                  child: Text('$units'),
                ),
              ),
          ],
        ),
        FilledButton(
          onPressed: () {
            ShopDesk.of(
              context,
            ).saveItem(widget.item.copyWith(stock: stock + _units));
            context.pop<void>();
          },
          child: Text('Add $_units'),
        ),
      ],
    );
  }
}
