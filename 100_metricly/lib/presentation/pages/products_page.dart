import 'package:metricly/core/core.dart';

import '../../domain/metric.dart';
import '../../domain/product.dart';
import '../widgets/metric_widgets.dart';
import '../widgets/trend_painter.dart';
import 'product_page.dart';

enum _Sort {
  revenue('Most revenue'),
  rising('Rising fastest'),
  falling('Falling fastest'),
  stock('Sold out soonest');

  const _Sort(this.label);

  final String label;
}

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _search = TextEditingController();
  String? _category;
  _Sort _sort = _Sort.revenue;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CollectionCubit<Product>>().items;
    final query = _search.text.trim().toLowerCase();
    final visible =
        all
            .where(
              (p) =>
                  (_category == null || p.category == _category) &&
                  p.name.toLowerCase().contains(query),
            )
            .toList()
          ..sort(
            (a, b) => switch (_sort) {
              _Sort.revenue => b.revenue(4).compareTo(a.revenue(4)),
              _Sort.rising => (b.trend(4) ?? 0).compareTo(a.trend(4) ?? 0),
              _Sort.falling => (a.trend(4) ?? 0).compareTo(b.trend(4) ?? 0),
              _Sort.stock => (a.daysOfStock ?? 9999).compareTo(
                b.daysOfStock ?? 9999,
              ),
            },
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final s in _Sort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchField(
              controller: _search,
              hint: 'Product name',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<String?>(
            values: [
              null,
              ...{for (final p in all) p.category},
            ],
            selected: _category,
            labelOf: (c) => c ?? 'All',
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onSelected: (c) => setState(() => _category = c),
          ),
          Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${_sort.label}, last 4 weeks against the 4 before',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: CollectionView<Product>(
              builder: (context, _) => visible.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No product found',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _search.clear();
                        _category = null;
                      }),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(indent: 16),
                      itemBuilder: (_, i) => _ProductRow(visible[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final days = product.daysOfStock;
    final short = days != null && days < 14;
    return InkWell(
      onTap: () => context.push<void>(ProductPage(id: product.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 14,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    short
                        ? 'Sold out in $days days'
                        : '${product.category} · ${product.units(4)} sold',
                    style: context.text.bodySmall?.copyWith(
                      color: short
                          ? context.colors.error
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Spark([
                for (final u in product.weeklyUnits.skip(14)) u.toDouble(),
              ], color: context.colors.primary),
            ),
            SizedBox(
              width: 74,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Metric.revenue.format(product.revenue(4).toDouble()),
                    style: context.text.titleSmall,
                  ),
                  Delta(Metric.revenue, product.trend(4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
