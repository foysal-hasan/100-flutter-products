import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../../domain/reorder.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/order_tile.dart';
import 'order_form_page.dart';
import 'reorder_page.dart';
import 'suppliers_page.dart';

enum _Tab {
  open('Open'),
  drafts('Drafts'),
  closed('Closed');

  const _Tab(this.label);

  final String label;

  bool accepts(PurchaseOrder o) => switch (this) {
    open => o.isOpen,
    drafts => o.status == OrderStatus.draft,
    closed => !o.isOpen && o.status != OrderStatus.draft,
  };
}

extension ReorderContext on BuildContext {
  Map<String, List<ReorderLine>> get reorderPlanNow => reorderPlan(
    products: watch<CollectionCubit<Product>>().items,
    movements: watch<CollectionCubit<Movement>>().items,
    orders: watch<CollectionCubit<PurchaseOrder>>().items,
    suppliers: watch<CollectionCubit<Supplier>>().items,
    now: DateTime.now(),
    coverDays: watch<PreferencesCubit>().state.coverDays,
  );
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  var _tab = _Tab.open;

  @override
  Widget build(BuildContext context) {
    final plan = context.reorderPlanNow;
    final lines = plan.values.fold(0, (sum, l) => sum + l.length);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase orders'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Suppliers',
              onPressed: () => context.push<void>(const SuppliersPage()),
              icon: const Icon(Icons.local_shipping_outlined),
            ),
          ),
        ],
      ),
      floatingActionButton: context.role.canOperate
          ? FloatingActionButton.extended(
              heroTag: 'new_order',
              onPressed: () => context.push<void>(const OrderFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Order'),
            )
          : null,
      body: CollectionView<PurchaseOrder>(
        builder: (context, orders) {
          final visible = orders.where(_tab.accepts).toList()
            ..sort(
              (a, b) => _tab == _Tab.open
                  ? a.expected.compareTo(b.expected)
                  : b.createdAt.compareTo(a.createdAt),
            );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              if (lines > 0) ...[
                Material(
                  color: context.colors.tertiary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  clipBehavior: Clip.antiAlias,
                  child: InfoTile(
                    leading: IconTile(
                      Icons.auto_awesome_rounded,
                      color: context.colors.tertiary,
                    ),
                    title: '${plural(lines, 'item')} to reorder',
                    subtitle:
                        'From ${plural(plan.length, 'supplier')}, based on sales and lead times',
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push<void>(const ReorderPage()),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              SegmentedButton<_Tab>(
                showSelectedIcon: false,
                segments: [
                  for (final tab in _Tab.values)
                    ButtonSegment(
                      value: tab,
                      label: Text(
                        '${tab.label} ${orders.where(tab.accepts).length}',
                      ),
                    ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
              const SizedBox(height: 14),
              if (visible.isEmpty)
                EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: switch (_tab) {
                    _Tab.open => 'No deliveries expected',
                    _Tab.drafts => 'No drafts',
                    _Tab.closed => 'No closed orders',
                  },
                )
              else
                RowGroup(children: [for (final o in visible) OrderTile(o)]),
            ],
          );
        },
      ),
    );
  }
}
