import 'package:solemate/core/core.dart';

import '../../domain/review.dart';
import '../../domain/sneaker.dart';
import '../../domain/sneaker_filter.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/sneaker_card.dart';

/// Searchable, filterable list of everything on sale.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, this.initial = const SneakerFilter()});

  final SneakerFilter initial;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _query = TextEditingController();
  late SneakerFilter _filter = widget.initial;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters(List<Sneaker> shoes) async {
    final next = await context.sheet<SneakerFilter>(
      (_) => FilterSheet(initial: _filter, shoes: shoes),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _query.clear();
    setState(() => _filter = const SneakerFilter());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('All sneakers')),
    body: CollectionView<Sneaker>(
      builder: (context, all) {
        final shoes = all.where((s) => !s.isDropOnly).toList();
        final ratings = ratingsOf(
          context.watch<CollectionCubit<Review>>().items,
        );
        final results = _filter.apply(
          shoes,
          now: DateTime.now(),
          ratingOf: (id) => ratings[id] ?? 0,
        );
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _query,
                        hint: 'Model, brand or colour',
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
                        onPressed: () => _openFilters(shoes),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ChoiceChips<String>(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                values: [
                  'All',
                  ...{for (final shoe in shoes) shoe.category},
                ],
                selected: _filter.category,
                onSelected: (category) => setState(
                  () => _filter = _filter.copyWith(category: category),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Text(
                  [
                    '${results.length} ${results.length == 1 ? 'pair' : 'pairs'}',
                    if (_filter.size != null)
                      'in ${context.sizes.format(_filter.size!)}',
                    if (_filter.onlyReduced) 'reduced',
                  ].join(', '),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (results.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No pairs match',
                  message: 'Try another size, price or spelling.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              )
            else
              SneakerGrid(results),
          ],
        );
      },
    ),
  );
}
