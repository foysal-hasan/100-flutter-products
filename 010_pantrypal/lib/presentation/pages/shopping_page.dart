import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/insights.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/shopping.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/entry_sheet.dart';
import 'put_away_page.dart';

class ShoppingPage extends StatelessWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lines = buildShoppingList(
      context.watch<CollectionCubit<PantryItem>>().items,
      context.watch<CollectionCubit<ShoppingEntry>>().items,
    );
    final open = lines.where((l) => !l.entry.inCart).toList();
    final cart = lines.where((l) => l.entry.inCart).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: 'Add to list',
            onPressed: () => context.sheet<void>((_) => const EntrySheet()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(
                onPressed: () => context.push<void>(
                  PutAwayPage(entries: [for (final l in cart) l.entry]),
                ),
                child: Text('Put away ${countLabel(cart.length, 'item')}'),
              ),
            ),
      body: lines.isEmpty
          ? EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'Fully stocked',
              message:
                  'Products come here by themselves when they run low. You can '
                  'also add anything else.',
              actionLabel: 'Add to list',
              onAction: () => context.sheet<void>((_) => const EntrySheet()),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: [
                _BudgetCard(lines: lines),
                for (final group in FoodGroup.values)
                  if (open.any((l) => l.entry.group == group)) ...[
                    SectionHeader(
                      group.label,
                      padding: const EdgeInsets.only(top: 20, bottom: 8),
                    ),
                    _Group(open.where((l) => l.entry.group == group).toList()),
                  ],
                if (cart.isNotEmpty) ...[
                  const SectionHeader(
                    'In the cart',
                    padding: EdgeInsets.only(top: 20, bottom: 8),
                  ),
                  _Group(cart),
                ],
              ],
            ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.lines});

  final List<ShoppingLine> lines;

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final budget = context.select((PreferencesCubit c) => c.state.budget);
    final spent = PantryInsights.from(
      context.watch<CollectionCubit<PantryEvent>>().items,
      now,
      monthCount: 1,
    ).thisMonth.bought;
    final cost = lines.fold(0, (sum, l) => sum + l.cost);
    final status = BudgetStatus.of(budget, spent, now);
    final after = status.left - cost;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.sm,
        children: [
          Text(
            'About ${context.money(cost)}',
            style: context.text.headlineSmall,
          ),
          if (budget > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 9,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: spent.clamp(0, budget) + 1,
                      child: ColoredBox(color: context.colors.primary),
                    ),
                    Expanded(
                      flex:
                          cost.clamp(0, (budget - spent).clamp(0, budget)) + 1,
                      child: ColoredBox(color: context.colors.tertiary),
                    ),
                    Expanded(
                      flex: after.clamp(0, budget) + 1,
                      child: ColoredBox(color: context.colors.outlineVariant),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              after >= 0
                  ? '${context.money(after)} of your budget left after this '
                        'shop'
                  : '${context.money(-after)} over your monthly budget',
              style: context.text.bodyMedium?.copyWith(
                color: after >= 0
                    ? context.colors.onSurfaceVariant
                    : context.colors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.lines);

  final List<ShoppingLine> lines;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, line) in lines.indexed) ...[
          if (i > 0) const Divider(indent: 52),
          _LineRow(line, key: ValueKey(line.entry.id)),
        ],
      ],
    ),
  );
}

class _LineRow extends StatelessWidget {
  const _LineRow(this.line, {super.key});

  final ShoppingLine line;

  /// Suggestions get stored as soon as they change.
  Future<void> _store(BuildContext context, ShoppingEntry entry) {
    final cubit = context.read<CollectionCubit<ShoppingEntry>>();
    return line.isStored
        ? cubit.update(entry)
        : cubit.add(
            ShoppingEntry(
              id: newId(),
              name: entry.name,
              quantity: entry.quantity,
              unit: entry.unit,
              group: entry.group,
              price: entry.price,
              itemId: entry.itemId,
              inCart: entry.inCart,
              skipped: entry.skipped,
            ),
          );
  }

  void _remove(BuildContext context) {
    final entry = line.entry;
    if (line.isLow) {
      _store(context, entry.copyWith(skipped: true));
      context.toast('${entry.name} skipped for this shop');
    } else {
      context.removeWithUndo<ShoppingEntry>(entry, entry.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = line.entry;
    final muted = context.colors.onSurfaceVariant;
    return InkWell(
      onTap: () => _store(context, entry.copyWith(inCart: !entry.inCart)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 2, 6),
        child: Row(
          spacing: Gap.md,
          children: [
            Icon(
              entry.inCart
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: entry.inCart ? context.colors.primary : muted,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.name,
                    style: context.text.titleSmall?.copyWith(
                      decoration: entry.inCart
                          ? TextDecoration.lineThrough
                          : null,
                      color: entry.inCart ? muted : null,
                    ),
                  ),
                  Text(
                    [
                      amountLabel(entry.quantity, entry.unit),
                      if (line.cost > 0) context.money(line.cost),
                      if (line.isLow) 'running low',
                    ].join(', '),
                    style: context.text.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            PopupMenuButton<VoidCallback>(
              tooltip: 'Options for ${entry.name}',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: () => _store(
                    context,
                    entry.copyWith(quantity: entry.quantity + 1),
                  ),
                  child: const Text('One more'),
                ),
                if (entry.quantity > 1)
                  PopupMenuItem(
                    value: () => _store(
                      context,
                      entry.copyWith(quantity: entry.quantity - 1),
                    ),
                    child: const Text('One less'),
                  ),
                PopupMenuItem(
                  value: () => _remove(context),
                  child: Text(line.isLow ? 'Skip this time' : 'Remove'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
