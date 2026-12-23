import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';
import '../actions.dart';
import '../cubits/bag_cubit.dart';
import '../formatting.dart';
import '../widgets/drink_art.dart';
import 'checkout_page.dart';
import 'item_page.dart';

class BagPage extends StatelessWidget {
  const BagPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<BagCubit>().state;
    final store = context.watchStore();
    final soldOut = bag
        .where((l) => l.item.soldOutAt.contains(store?.id))
        .map((l) => l.item.name)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Your bag')),
      bottomNavigationBar: bag.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(
                onPressed: soldOut.isNotEmpty
                    ? null
                    : () => context.push<void>(const CheckoutPage()),
                child: Text(
                  soldOut.isEmpty
                      ? 'Choose pickup  ·  ${usd(bag.subtotal)}'
                      : 'Remove sold out items',
                ),
              ),
            ),
      body: bag.isEmpty
          ? EmptyState(
              icon: Icons.local_mall_outlined,
              title: 'Nothing brewing yet',
              message: 'Add a drink and skip the queue.',
              actionLabel: 'See the menu',
              onAction: () => AppShell.goTo(context, 1),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                if (soldOut.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: Text(
                      '${soldOut.join(', ')} sold out at ${store?.name}.',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ),
                for (final (i, line) in bag.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: _BagRow(line: line, index: i),
                  ),
                const _PairWith(),
              ],
            ),
    );
  }
}

class _BagRow extends StatelessWidget {
  const _BagRow({required this.line, required this.index});

  final BagLine line;
  final int index;

  void _setQuantity(BuildContext context, int quantity) {
    final bag = context.read<BagCubit>();
    final before = bag.state;
    bag.setQuantity(index, quantity);
    if (quantity == 0) {
      context.undoBar('${line.item.name} removed', () => bag.restore(before));
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(10),
    onTap: !line.item.isDrink
        ? null
        : () => context.push<void>(
            ItemPage(item: line.item, initial: line, editIndex: index),
          ),
    child: Row(
      spacing: Gap.md,
      children: [
        SizedBox(
          width: 78,
          height: 90,
          child: ItemArt(line.item, config: line.config, radius: 16),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.item.name, style: context.text.titleMedium),
              Text(
                line.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      usd(line.total),
                      style: context.text.titleSmall?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  QuantityStepper(
                    value: line.quantity,
                    min: 0,
                    max: BagLine.maxQuantity,
                    onChanged: (v) => _setQuantity(context, v),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Suggests baked goods while the bag only holds drinks.
class _PairWith extends StatelessWidget {
  const _PairWith();

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<BagCubit>();
    if (bag.state.any((l) => !l.item.isDrink)) return const SizedBox.shrink();
    final store = context.watchStore();
    final food = context
        .watch<CollectionCubit<MenuItem>>()
        .items
        .where((m) => !m.isDrink && !m.soldOutAt.contains(store?.id))
        .toList();
    return Column(
      children: [
        const SectionHeader(
          'Goes well with',
          padding: EdgeInsets.only(top: 12, bottom: 10),
        ),
        SizedBox(
          height: 156,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: food.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
            itemBuilder: (context, i) => SizedBox(
              width: 128,
              child: AppCard(
                padding: const EdgeInsets.all(8),
                onTap: () => bag.add(BagLine(item: food[i])),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox.expand(
                        child: ItemArt(food[i], radius: 14),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      food[i].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge,
                    ),
                    Text(
                      '+ ${usd(food[i].price)}',
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
