import 'package:simmer/core/core.dart';

import '../../domain/recipe.dart';
import '../../domain/shopping.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/shopping_sheets.dart';
import '../../domain/measure.dart';

class ShoppingPage extends StatelessWidget {
  const ShoppingPage({super.key});

  Future<void> _clearBought(
    BuildContext context,
    List<ShoppingItem> bought,
  ) async {
    final cubit = context.read<CollectionCubit<ShoppingItem>>();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${countLabel(bought.length, 'item')} cleared'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              for (final item in bought) {
                await cubit.add(item);
              }
            },
          ),
        ),
      );
    for (final item in bought) {
      await cubit.remove(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bought = context
        .watch<CollectionCubit<ShoppingItem>>()
        .items
        .where((i) => i.checked)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping'),
        actions: [
          if (bought.isNotEmpty)
            TextButton(
              onPressed: () => _clearBought(context, bought),
              child: const Text('Clear bought'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add item',
        onPressed: () => context.sheet<void>((_) => const AddItemSheet()),
        child: const Icon(Icons.add_rounded),
      ),
      body: CollectionView<ShoppingItem>(
        empty: EmptyState(
          icon: Icons.shopping_basket_outlined,
          title: 'Nothing to buy',
          message: 'Add a recipe or shop for your whole week from the plan.',
          actionLabel: 'Open the plan',
          onAction: () => AppShell.goTo(context, 2),
        ),
        builder: (context, items) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Text(
              '${bought.length} of ${items.length} in the basket',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.sm),
            LinearProgressIndicator(
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: context.colors.tertiary,
              backgroundColor: context.colors.outlineVariant,
              value: bought.length / items.length,
            ),
            for (final aisle in Aisle.values)
              if (items.any((i) => i.aisle == aisle && !i.checked)) ...[
                SectionHeader(
                  aisle.label,
                  padding: const EdgeInsets.only(top: 20, bottom: 8),
                ),
                _ItemGroup(
                  items.where((i) => i.aisle == aisle && !i.checked).toList(),
                ),
              ],
            if (bought.isNotEmpty) ...[
              const SectionHeader(
                'In the basket',
                padding: EdgeInsets.only(top: 20, bottom: 8),
              ),
              _ItemGroup(bought),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemGroup extends StatelessWidget {
  const _ItemGroup(this.items);

  final List<ShoppingItem> items;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const Divider(indent: 52),
          _ItemRow(item, key: ValueKey(item.id)),
        ],
      ],
    ),
  );
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(this.item, {super.key});

  final ShoppingItem item;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionCubit<ShoppingItem>>();
    final system = context.select((PreferencesCubit c) => c.state.system);
    final muted = context.colors.onSurfaceVariant;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: context.colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colors.onError,
        ),
      ),
      onDismissed: (_) => context.removeWithUndo<ShoppingItem>(item, item.name),
      child: InkWell(
        onTap: () => cubit.update(item.copyWith(checked: !item.checked)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: Gap.md,
            children: [
              Icon(
                item.checked
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: item.checked ? context.colors.tertiary : muted,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: context.text.bodyLarge?.copyWith(
                        color: item.checked ? muted : null,
                        decoration: item.checked
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (item.recipes.isNotEmpty)
                      Text(
                        item.recipes.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
              if (item.amount > 0)
                Text(
                  formatQuantity(item.amount, item.unit, system),
                  style: context.text.titleSmall?.copyWith(
                    color: item.checked ? muted : context.colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
