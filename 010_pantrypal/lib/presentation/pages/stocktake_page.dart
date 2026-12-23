import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/stocktake.dart';
import '../../domain/storage_spot.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/product_art.dart';

/// Counts one storage place and corrects the difference.
class StocktakePage extends StatefulWidget {
  const StocktakePage({super.key});

  @override
  State<StocktakePage> createState() => _StocktakePageState();
}

class _StocktakePageState extends State<StocktakePage> {
  String? _spotId;
  final Map<String, int> _counts = {};

  Future<void> _save(List<StockCorrection> changes) async {
    final items = context.read<CollectionCubit<PantryItem>>();
    final events = context.read<CollectionCubit<PantryEvent>>();
    final log = [
      for (final c in changes)
        context.eventFor(
          c.item,
          EventKind.corrected,
          c.difference.abs(),
          value: 0,
          reason: c.difference > 0 ? 'Found more' : 'Fewer than recorded',
        ),
    ];
    context
      ..undoBar('${countLabel(changes.length, 'product')} corrected', () async {
        for (final c in changes) {
          await items.update(c.item);
        }
        for (final event in log) {
          await events.remove(event.id);
        }
      })
      ..pop<void>();
    for (final (i, change) in changes.indexed) {
      if (await items.update(change.apply(Clock.now(), newId))) {
        await events.add(log[i]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spots = context.watch<CollectionCubit<StorageSpot>>().items;
    final all = context.watch<CollectionCubit<PantryItem>>().items;
    final spotId = _spotId ?? spots.firstOrNull?.id;
    final items = all.where((i) => i.spotId == spotId).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final changes = corrections(all, _counts);
    return Scaffold(
      appBar: AppBar(title: const Text('Quick count')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: changes.isEmpty ? null : () => _save(changes),
          child: Text(
            changes.isEmpty
                ? 'Everything matches'
                : 'Correct ${countLabel(changes.length, 'product')}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          Text(
            'What is really there? Missing food counts as used, oldest first.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (spots.isNotEmpty)
            ChoiceChips<StorageSpot>(
              values: spots,
              selected: spots.firstWhere((s) => s.id == spotId),
              labelOf: (s) => s.name,
              onSelected: (s) => setState(() => _spotId = s.id),
            ),
          const SizedBox(height: Gap.md),
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Nothing stored here',
            ),
          for (final i in items)
            _CountRow(
              item: i,
              count: _counts[i.id] ?? i.quantity,
              onChanged: (v) => setState(() => _counts[i.id] = v),
            ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.item,
    required this.count,
    required this.onChanged,
  });

  final PantryItem item;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final difference = count - item.quantity;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        spacing: Gap.md,
        children: [
          ProductTile(item.art, size: 48, faded: count == 0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  difference == 0
                      ? amountLabel(item.quantity, item.unit)
                      : '${difference > 0 ? '+' : ''}$difference compared '
                            'with the record',
                  style: context.text.bodySmall?.copyWith(
                    color: difference == 0
                        ? context.colors.onSurfaceVariant
                        : const Color(0xFFC47A12),
                  ),
                ),
              ],
            ),
          ),
          QuantityStepper(value: count, min: 0, onChanged: onChanged),
        ],
      ),
    );
  }
}
