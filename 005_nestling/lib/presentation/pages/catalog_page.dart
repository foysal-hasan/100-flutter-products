import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/home_widgets.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, this.initial = const FurnitureFilter()});

  final FurnitureFilter initial;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _query = TextEditingController();
  late FurnitureFilter _filter = widget.initial;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<FurnitureFilter>(
      (_) => FilterSheet(initial: _filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _query.clear();
    setState(() => _filter = const FurnitureFilter());
  }

  @override
  Widget build(BuildContext context) {
    final units = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(_filter.room ?? 'All furniture')),
      body: CollectionView<Furniture>(
        builder: (context, pieces) {
          final results = _filter.apply(pieces);
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    spacing: Gap.sm,
                    children: [
                      Expanded(
                        child: SearchField(
                          controller: _query,
                          hint: 'Name, material or colour',
                          onChanged: (query) => setState(
                            () => _filter = _filter.copyWith(query: query),
                          ),
                        ),
                      ),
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
                ),
              ),
              SliverToBoxAdapter(
                child: ChoiceChips<String?>(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  values: [
                    null,
                    ...{for (final piece in pieces) piece.room},
                  ],
                  selected: _filter.room,
                  labelOf: (room) => room ?? 'All rooms',
                  onSelected: (room) => setState(
                    () => _filter = _filter.copyWith(room: () => room),
                  ),
                ),
              ),
              if (_filter.maxWidthCm != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      '${results.length} pieces up to '
                      '${units.length(_filter.maxWidthCm!)} wide',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ),
              if (results.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.chair_outlined,
                    title: 'Nothing fits these filters',
                    message: 'Try a wider size or another room.',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          mainAxisExtent: 238,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 18,
                        ),
                    itemCount: results.length,
                    itemBuilder: (context, index) => PieceCard(results[index]),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
