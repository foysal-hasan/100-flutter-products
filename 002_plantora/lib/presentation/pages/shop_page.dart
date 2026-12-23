import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import '../../domain/product.dart';
import '../widgets/account_actions.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/plant_shelf.dart';
import '../widgets/product_thumb.dart';
import '../widgets/save_button.dart';
import 'plant_page.dart';
import 'supply_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _query = TextEditingController();
  PlantFilter _filter = const PlantFilter();
  bool _showSupplies = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<PlantFilter>(
      (_) => FilterSheet(initial: _filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _query.clear();
    setState(() => _filter = const PlantFilter());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('Shop'),
      actions: const [AccountActions()],
    ),
    body: CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Gap.md,
              children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Plants')),
                    ButtonSegment(value: true, label: Text('Supplies')),
                  ],
                  selected: {_showSupplies},
                  onSelectionChanged: (values) =>
                      setState(() => _showSupplies = values.first),
                ),
                Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _query,
                        hint: _showSupplies
                            ? 'Soil, food, pots'
                            : 'Common or Latin name',
                        onChanged: (query) => setState(
                          () => _filter = _filter.copyWith(query: query),
                        ),
                      ),
                    ),
                    if (!_showSupplies)
                      Badge.count(
                        count: _filter.activeCount,
                        isLabelVisible: _filter.activeCount > 0,
                        child: IconButton.filled(
                          tooltip: 'Filters',
                          onPressed: _openFilters,
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ),
                  ],
                ),
                if (!_showSupplies)
                  ChoiceChips<CareLevel?>(
                    values: const [null, ...CareLevel.values],
                    selected: _filter.care,
                    labelOf: (care) => care?.label ?? 'All plants',
                    onSelected: (care) => setState(
                      () => _filter = _filter.copyWith(care: () => care),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_showSupplies)
          _Supplies(query: _filter.query, onClear: _clear)
        else
          _Plants(filter: _filter, onClear: _clear),
      ],
    ),
  );
}

class _Plants extends StatelessWidget {
  const _Plants({required this.filter, required this.onClear});

  final PlantFilter filter;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CollectionCubit<Plant>>().state;
    if (state.items.isEmpty) {
      return SliverToBoxAdapter(
        child: CollectionView<Plant>(builder: (_, _) => const SizedBox()),
      );
    }
    final results = filter.apply(state.items);
    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.grass_rounded,
          title: 'This shelf is bare',
          message: 'No plants match these filters.',
          actionLabel: 'Clear filters',
          onAction: onClear,
        ),
      );
    }
    return ShelfList([
      for (final plant in results)
        ShelfItem(
          species: plant,
          title: plant.name,
          subtitle: plant.stock == 0
              ? 'Growing, back soon'
              : '${Fmt.money(plant.price, decimals: 0)}, '
                    '${plant.care.label.toLowerCase()}',
          onTap: () => context.push<void>(PlantPage(plantId: plant.id)),
          trailing: SaveButton(productId: plant.id),
        ),
    ]);
  }
}

class _Supplies extends StatelessWidget {
  const _Supplies({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final term = query.trim().toLowerCase();
    final results = context
        .watch<CollectionCubit<Supply>>()
        .items
        .where((s) => '${s.name} ${s.kind.label}'.toLowerCase().contains(term))
        .toList();
    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.handyman_outlined,
          title: 'Nothing found',
          actionLabel: 'Clear search',
          onAction: onClear,
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList.separated(
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final supply = results[index];
          return AppCard(
            padding: const EdgeInsets.all(12),
            onTap: () => context.push<void>(SupplyPage(supplyId: supply.id)),
            child: Row(
              spacing: 14,
              children: [
                ProductThumb(productId: supply.id, size: 72),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(supply.name, style: context.text.titleMedium),
                      Text(
                        '${supply.kind.label}, ${supply.size}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(Fmt.money(supply.price), style: context.text.titleMedium),
              ],
            ),
          );
        },
      ),
    );
  }
}
