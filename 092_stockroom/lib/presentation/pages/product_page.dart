import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../../domain/reorder.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/category_style.dart';
import '../widgets/movement_tile.dart';
import '../widgets/product_actions.dart';
import '../widgets/product_row.dart';
import 'label_page.dart';
import 'movements_page.dart';
import 'product_form_page.dart';
import 'supplier_page.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key, required this.productId});

  final String productId;

  Future<void> _delete(BuildContext context, Product product) async {
    final products = context.read<CollectionCubit<Product>>();
    final desk = StockDesk.of(context);
    final confirmed = await context.confirm(
      title: 'Delete ${product.name}?',
      message: 'Its movement history is kept.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    products.remove(product.id);
    desk.log('Items', 'Deleted ${product.name}');
    context
      ..undoToast('${product.name} deleted', () {
        products.add(product);
        desk.log('Items', 'Restored ${product.name}');
      })
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final product = context.watch<CollectionCubit<Product>>().byId(productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'This item was deleted',
        ),
      );
    }
    final now = DateTime.now();
    final movements = context.watch<CollectionCubit<Movement>>().items;
    final history = movements.where((m) => m.productId == productId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final incoming = onOrder(
      productId,
      context.watch<CollectionCubit<PurchaseOrder>>().items,
    );
    final cover = daysOfCover(product, dailyUsage(productId, movements, now));
    final supplier = context.watch<CollectionCubit<Supplier>>().byId(
      product.supplierId ?? '',
    );
    final role = context.role;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Shelf label',
            onPressed: () => context.push<void>(LabelPage(product: product)),
            icon: const Icon(Icons.qr_code_2_rounded),
          ),
          if (role.canManage) ...[
            IconButton(
              tooltip: 'Edit item',
              onPressed: () =>
                  context.push<void>(ProductFormPage(product: product)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: product.isOut
                  ? 'Delete item'
                  : 'Items with stock cannot be deleted',
              onPressed: product.isOut ? () => _delete(context, product) : null,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              BinLabel(product, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: context.text.headlineSmall),
                    const SizedBox(height: 2),
                    Muted('${product.sku} · ${product.category}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _LevelCard(product: product, incoming: incoming, coverDays: cover),
          const SectionHeader('By location'),
          _LocationSplit(product),
          const SectionHeader('Last 30 days'),
          AppCard(
            child: LineChart(
              height: 96,
              values: [
                for (final units in stockHistory(product, movements, now))
                  units.toDouble(),
              ],
              labels: [
                Fmt.dayMonth(now.subtract(const Duration(days: 29))),
                'Today',
              ],
            ),
          ),
          const SectionHeader('Pricing and supply'),
          RowGroup(
            children: [
              DetailRow('Average cost', context.money(product.cost)),
              DetailRow('Sales price', context.money(product.price)),
              DetailRow('Margin', Fmt.percent(product.margin)),
              DetailRow('Stock value', context.money(product.costValue)),
              if (supplier != null)
                InfoTile(
                  title: supplier.name,
                  subtitle:
                      'Delivers in ${supplier.leadDays} days, packs of ${product.packSize}',
                  leading: const IconTile(Icons.local_shipping_outlined),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(SupplierPage(supplierId: supplier.id)),
                ),
            ],
          ),
          SectionHeader(
            'History',
            actionLabel: history.length > 5 ? 'View all' : null,
            onAction: () => context.push<void>(
              MovementsPage(productId: productId, title: product.name),
            ),
          ),
          if (history.isEmpty)
            const AppCard(child: Text('No movements yet.'))
          else
            RowGroup(
              children: [
                for (final m in history.take(5))
                  MovementTile(m, showProduct: false),
              ],
            ),
        ],
      ),
      bottomNavigationBar: role.canOperate ? ProductActions(product) : null,
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.product,
    required this.incoming,
    required this.coverDays,
  });

  final Product product;
  final int incoming;
  final int? coverDays;

  @override
  Widget build(BuildContext context) {
    final color = product.isOut
        ? context.colors.error
        : product.isLow
        ? context.colors.tertiary
        : context.colors.primary;
    return AppCard(
      child: Row(
        spacing: 18,
        children: [
          ProgressRing(
            value: product.fill,
            size: 92,
            thickness: 10,
            color: color,
            child: Icon(
              categoryIcon(product.category),
              color: categoryColor(product.category),
              size: 30,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  child: Text(
                    '${Fmt.number(product.quantity)} on hand',
                    style: context.text.headlineSmall,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.isOut
                      ? 'Out of stock'
                      : product.isLow
                      ? 'Low, reorder at ${product.reorderLevel}'
                      : 'Reorder at ${product.reorderLevel}',
                  style: context.text.titleSmall?.copyWith(
                    color: product.isLow
                        ? color
                        : context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Muted(
                  [
                    if (coverDays != null) 'Lasts about $coverDays days',
                    if (incoming > 0) '$incoming on order',
                    if (coverDays == null && incoming == 0) 'No recent sales',
                  ].join('\n'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationSplit extends StatelessWidget {
  const _LocationSplit(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final locations = context.watch<CollectionCubit<Location>>().items;
    return AppCard(
      child: Column(
        spacing: 14,
        children: [
          for (final l in locations)
            ShareRow(
              label: l.name,
              value: Fmt.number(product.at(l.id)),
              share: product.quantity == 0
                  ? 0
                  : product.at(l.id) / product.quantity,
            ),
        ],
      ),
    );
  }
}
