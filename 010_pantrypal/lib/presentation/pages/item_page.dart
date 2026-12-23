import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_spot.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/batch_card.dart';
import '../widgets/event_row.dart';
import '../widgets/item_sheets.dart';
import '../widgets/option_row.dart';
import '../widgets/product_art.dart';
import '../widgets/shelf.dart';
import 'item_form_page.dart';

class ItemPage extends StatelessWidget {
  const ItemPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final item = context.select((CollectionCubit<PantryItem> c) => c.byId(id));
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'This product was removed',
        ),
      );
    }
    final soon = context.select((PreferencesCubit c) => c.state.soonDays);
    final freshness = item.freshness(Clock.now(), soon);
    final spot = context.select(
      (CollectionCubit<StorageSpot> c) => c.byId(item.spotId),
    );
    final history =
        context
            .watch<CollectionCubit<PantryEvent>>()
            .items
            .where((e) => e.itemId == id)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit product',
            onPressed: () => context.push<void>(ItemFormPage(existing: item)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove product',
            onPressed: () => context
              ..removeWithUndo<PantryItem>(item, item.name)
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.sheet<void>((_) => AddStockSheet(item: item)),
                child: const Text('Add stock'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: item.quantity == 0
                    ? null
                    : item.quantity == 1
                    ? () => context.useItem(item, 1)
                    : () => context.sheet<void>((_) => UseSheet(item: item)),
                child: Text(item.quantity == 1 ? 'Use the last one' : 'Use'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            height: 196,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: freshnessColor(freshness).withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: ProductArt(item.art, size: 138, faded: item.quantity == 0),
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(item.name, style: context.text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            item.nextExpiry == null
                ? 'Out of stock'
                : '${amountLabel(item.quantity, item.unit)}, '
                      '${expiryLabel(item.nextExpiry!).toLowerCase()}',
            style: context.text.bodyLarge?.copyWith(
              color: freshness == Freshness.fresh
                  ? context.colors.onSurfaceVariant
                  : freshnessColor(freshness),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            Text(item.note, style: context.text.bodyLarge),
          ],
          const SizedBox(height: Gap.lg),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: spotIcon(spot?.kind ?? SpotKind.cupboard),
                title: spot?.name ?? 'No storage place',
                subtitle: 'Tap to move it',
                onTap: () => context.sheet<void>((_) => MoveSheet(item: item)),
              ),
              OptionRow(
                icon: Icons.shopping_basket_outlined,
                title: item.isLow
                    ? 'On the shopping list'
                    : 'Buy again at ${item.minimum}',
                subtitle:
                    'Stock up to ${amountLabel(item.target, item.unit)}, '
                    '${context.money(item.price)} each',
                onTap: () => context.addToShopping(item),
                trailing: Icon(
                  item.isLow
                      ? Icons.check_rounded
                      : Icons.add_shopping_cart_rounded,
                  color: context.colors.primary,
                  size: 20,
                ),
              ),
            ],
          ),
          SectionHeader(item.batches.length == 1 ? 'Stock' : 'Stock by date'),
          if (item.batches.isEmpty)
            Text(
              'None left. Add stock after your next shop.',
              style: context.text.bodyLarge,
            ),
          for (final batch in item.byExpiry)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: BatchCard(item: item, batch: batch),
            ),
          if (history.isNotEmpty) ...[
            const SectionHeader('History'),
            for (final e in history.take(8)) EventRow(event: e, named: false),
          ],
        ],
      ),
    );
  }
}
