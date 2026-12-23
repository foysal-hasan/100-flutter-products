import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/product_row.dart';
import 'product_form_page.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final _search = TextEditingController();
  var _query = '';
  var _category = 'All';
  var _stock = StockFilter.all;
  var _sort = ProductSort.bin;
  String? _location;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int get _filters =>
      (_stock == StockFilter.all ? 0 : 1) + (_location == null ? 0 : 1);

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _category = 'All';
      _stock = StockFilter.all;
      _location = null;
    });
  }

  void _openFilters() {
    final locations = context.read<CollectionCubit<Location>>().items;
    context.sheet<void>(
      (_) => StatefulBuilder(
        builder: (context, refresh) {
          void change(VoidCallback update) {
            setState(update);
            refresh(() {});
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter and sort', style: context.text.titleLarge),
              const SectionHeader('Stock level'),
              WrapChips<StockFilter>(
                values: StockFilter.values,
                selected: _stock,
                labelOf: (s) => s.label,
                onSelected: (s) => change(() => _stock = s),
              ),
              const SectionHeader('Location'),
              WrapChips<String?>(
                values: [null, for (final l in locations) l.id],
                selected: _location,
                labelOf: (id) => id == null
                    ? 'All locations'
                    : locations.firstWhere((l) => l.id == id).name,
                onSelected: (id) => change(() => _location = id),
              ),
              const SectionHeader('Sort by'),
              WrapChips<ProductSort>(
                values: ProductSort.values,
                selected: _sort,
                labelOf: (s) => s.label,
                onSelected: (s) => change(() => _sort = s),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.pop<void>(),
                  child: const Text('Done'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Stock'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Filter and sort',
            onPressed: _openFilters,
            icon: Badge.count(
              count: _filters,
              isLabelVisible: _filters > 0,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ),
      ],
    ),
    floatingActionButton: context.role.canManage
        ? FloatingActionButton.extended(
            heroTag: 'new_product',
            onPressed: () => context.push<void>(const ProductFormPage()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Item'),
          )
        : null,
    body: CollectionView<Product>(
      builder: (context, products) {
        final visible =
            products
                .where(
                  (p) =>
                      p.matches(_query) &&
                      (_category == 'All' || p.category == _category) &&
                      _stock.accepts(p) &&
                      (_location == null || p.at(_location!) > 0),
                )
                .toList()
              ..sort(_sort.compare);
        final value = visible.fold<double>(0, (s, p) => s + p.costValue);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            SearchField(
              controller: _search,
              hint: 'Name, SKU or bin',
              onChanged: (q) => setState(() => _query = q.trim()),
            ),
            const SizedBox(height: 12),
            ChoiceChips<String>(
              values: const ['All', ...productCategories],
              selected: _category,
              onSelected: (c) => setState(() => _category = c),
            ),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No items match',
                message: 'Try another search or fewer filters.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              )
            else ...[
              Row(
                children: [
                  Expanded(child: Muted('${visible.length} items')),
                  Muted('${context.money(value, decimals: 0)} at cost'),
                ],
              ),
              const SizedBox(height: 8),
              RowGroup(
                children: [
                  for (final p in visible) ProductRow(p, locationId: _location),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );
}
