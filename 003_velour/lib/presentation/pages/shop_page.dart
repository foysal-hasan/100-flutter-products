import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/house_widgets.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _query = TextEditingController();
  GarmentFilter _filter = const GarmentFilter();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<GarmentFilter>(
      (_) => FilterSheet(initial: _filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _query.clear();
    setState(() => _filter = const GarmentFilter());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('The shop'),
      actions: const [InboxButton(), SizedBox(width: 8)],
    ),
    body: CollectionView<Garment>(
      builder: (context, pieces) {
        final hides = context.watch<PreferencesCubit>().state.hidesSoldOut;
        final results = _filter
            .apply(pieces)
            .where((p) => !hides || !p.isSoldOut)
            .toList();
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              sliver: SliverToBoxAdapter(
                child: Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _query,
                        hint: 'Silk, navy, trench',
                        onChanged: (query) => setState(
                          () => _filter = _filter.copyWith(query: query),
                        ),
                      ),
                    ),
                    Badge.count(
                      count: _filter.activeCount,
                      isLabelVisible: _filter.activeCount > 0,
                      child: IconButton(
                        tooltip: 'Filters',
                        onPressed: _openFilters,
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ChoiceChips<GarmentCut?>(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                values: const [null, ...GarmentCut.values],
                selected: _filter.cut,
                labelOf: (cut) => cut?.label ?? 'Everything',
                onSelected: (cut) =>
                    setState(() => _filter = _filter.copyWith(cut: () => cut)),
              ),
            ),
            if (results.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.checkroom_outlined,
                  title: 'Nothing on this rail',
                  message: 'Try a fabric, a colour or another size.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: 290,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 22,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, index) => PieceTile(results[index]),
                ),
              ),
          ],
        );
      },
    ),
  );
}
