import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../../domain/stock_count.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/category_style.dart';
import '../widgets/form_fields.dart';
import '../widgets/movement_tile.dart';
import 'count_page.dart';
import '../widgets/tone_pill.dart';

class CountsPage extends StatelessWidget {
  const CountsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Stock counts')),
    floatingActionButton: context.role.canOperate
        ? FloatingActionButton.extended(
            heroTag: 'new_count',
            onPressed: () =>
                context.sheet<void>((_) => const StartCountSheet()),
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Count'),
          )
        : null,
    body: CollectionView<StockCount>(
      empty: const EmptyState(
        icon: Icons.fact_check_outlined,
        title: 'No counts yet',
        message: 'Count a few shelves each week instead of everything at once.',
      ),
      builder: (context, counts) {
        final sorted = [...counts]
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            for (final count in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CountCard(count),
              ),
          ],
        );
      },
    ),
  );
}

class _CountCard extends StatelessWidget {
  const _CountCard(this.count);

  final StockCount count;

  @override
  Widget build(BuildContext context) {
    final isCounting = count.status == CountStatus.counting;
    return AppCard(
      onTap: () => context.push<void>(CountPage(countId: count.id)),
      child: Row(
        spacing: 14,
        children: [
          ProgressRing(
            value: isCounting
                ? count.countedLines / count.lines.length
                : count.accuracy,
            size: 56,
            thickness: 6,
            color: count.status.color,
            child: Text(
              isCounting
                  ? '${count.countedLines}/${count.lines.length}'
                  : Fmt.percent(count.accuracy),
              style: context.text.labelMedium,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${count.number} · ${context.locationName(count.locationId)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Muted(
                  '${count.countedBy}, ${Fmt.dayMonth(count.startedAt)}',
                  maxLines: 1,
                ),
                const SizedBox(height: 6),
                TonePill(
                  isCounting
                      ? count.status.label
                      : '${count.status.label}, ${plural(count.differences.length, 'difference')}',
                  color: count.status.color,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// Chooses which shelves to count.
class StartCountSheet extends StatefulWidget {
  const StartCountSheet({super.key});

  @override
  State<StartCountSheet> createState() => _StartCountSheetState();
}

class _StartCountSheetState extends State<StartCountSheet> {
  late var _location = context.read<PreferencesCubit>().state.homeLocation;
  var _category = 'All';

  @override
  Widget build(BuildContext context) {
    final locations = context.watch<CollectionCubit<Location>>();
    final products =
        context
            .watch<CollectionCubit<Product>>()
            .items
            .where((p) => _category == 'All' || p.category == _category)
            .toList()
          ..sort((a, b) => a.bin.compareTo(b.bin));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Start a count', style: context.text.titleLarge),
        const SectionHeader('Where'),
        WrapChips<String>(
          values: [for (final l in locations.items) l.id],
          selected: _location,
          labelOf: (id) => locations.byId(id)!.name,
          onSelected: (id) => setState(() => _location = id),
        ),
        const SectionHeader('Which shelves'),
        WrapChips<String>(
          values: const ['All', ...productCategories],
          selected: _category,
          labelOf: (c) => c,
          onSelected: (c) => setState(() => _category = c),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: products.isEmpty
              ? null
              : () {
                  final desk = StockDesk.of(context);
                  final numbers = context
                      .read<CollectionCubit<StockCount>>()
                      .items
                      .map((c) => c.number);
                  final count = StockCount(
                    id: newId(),
                    number: nextNumber(numbers, 'SC'),
                    locationId: _location,
                    startedAt: DateTime.now(),
                    countedBy: desk.actor,
                    lines: [
                      for (final p in products)
                        CountLine(
                          productId: p.id,
                          name: p.name,
                          bin: p.bin,
                          expected: p.at(_location),
                        ),
                    ],
                  );
                  desk.startCount(count, locations.byId(_location)!.name);
                  context
                    ..pop<void>()
                    ..push<void>(CountPage(countId: count.id));
                },
          child: Text('Count ${plural(products.length, 'item')}'),
        ),
      ],
    );
  }
}
