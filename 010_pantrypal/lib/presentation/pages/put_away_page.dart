import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/shopping.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/product_art.dart';

/// Checks quantities and dates of a finished shop, then stocks the shelves.
class PutAwayPage extends StatefulWidget {
  const PutAwayPage({super.key, required this.entries});

  final List<ShoppingEntry> entries;

  @override
  State<PutAwayPage> createState() => _PutAwayPageState();
}

class _PutAwayPageState extends State<PutAwayPage> {
  final Map<String, int> _quantities = {};
  final Map<String, DateTime> _dates = {};
  bool _saving = false;

  int _quantity(ShoppingEntry e) => _quantities[e.id] ?? e.quantity;

  DateTime _date(PantryItem item) {
    final now = Clock.now();
    return _dates[item.id] ??
        DateTime(now.year, now.month, now.day + item.shelfDays);
  }

  Future<void> _pickDate(PantryItem item) async {
    final now = Clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date(item),
      firstDate: now.dateOnly,
      lastDate: DateTime(now.year + 12),
    );
    if (picked != null && mounted) setState(() => _dates[item.id] = picked);
  }

  Future<void> _save() async {
    final items = context.read<CollectionCubit<PantryItem>>();
    final events = context.read<CollectionCubit<PantryEvent>>();
    final list = context.read<CollectionCubit<ShoppingEntry>>();
    setState(() => _saving = true);
    for (final entry in widget.entries) {
      final item = entry.itemId == null ? null : items.byId(entry.itemId!);
      final quantity = _quantity(entry);
      if (item != null && quantity > 0) {
        final event = context.eventFor(item, EventKind.bought, quantity);
        final saved = await items.update(
          item.add(
            Batch(
              id: newId(),
              quantity: quantity,
              addedOn: Clock.now().dateOnly,
              expiresOn: _date(item).dateOnly,
            ),
          ),
        );
        if (saved) await events.add(event);
      }
      await list.remove(entry.id);
      if (!mounted) return;
    }
    // Skipped products may be suggested again on the next list.
    for (final entry in list.items.where((e) => e.skipped).toList()) {
      await list.remove(entry.id);
    }
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast('Everything is in its place');
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<CollectionCubit<PantryItem>>();
    final total = widget.entries.fold(
      0,
      (sum, e) => sum + _quantity(e) * e.price,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Put away')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(
            _saving ? 'Putting away' : 'Done  ·  ${context.money(total)}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          Text(
            'Dates are suggestions. Tap one to match the package.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          for (final entry in widget.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _EntryCard(
                entry: entry,
                item: entry.itemId == null ? null : items.byId(entry.itemId!),
                quantity: _quantity(entry),
                dateOf: _date,
                onQuantity: (v) => setState(() => _quantities[entry.id] = v),
                onDate: _pickDate,
              ),
            ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.item,
    required this.quantity,
    required this.dateOf,
    required this.onQuantity,
    required this.onDate,
  });

  final ShoppingEntry entry;

  /// Null for one-off purchases that are not tracked.
  final PantryItem? item;
  final int quantity;
  final DateTime Function(PantryItem item) dateOf;
  final ValueChanged<int> onQuantity;
  final ValueChanged<PantryItem> onDate;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        spacing: Gap.md,
        children: [
          ProductTile(item?.art ?? 'pack', size: 54),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name, style: context.text.titleSmall),
                item == null
                    ? Text(
                        'Not tracked in the pantry',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      )
                    : InkWell(
                        onTap: () => onDate(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'Until ${Fmt.date(dateOf(item))}',
                            style: context.text.labelLarge?.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
          QuantityStepper(value: quantity, min: 0, onChanged: onQuantity),
        ],
      ),
    );
  }
}
