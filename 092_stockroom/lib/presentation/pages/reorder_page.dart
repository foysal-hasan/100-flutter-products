import 'package:stockroom/core/core.dart';

import '../../domain/purchase_order.dart';
import '../../domain/reorder.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/product_row.dart';
import 'order_form_page.dart';
import 'orders_page.dart';

/// Suggested purchases grouped by supplier.
class ReorderPage extends StatelessWidget {
  const ReorderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final plan = context.reorderPlanNow;
    final suppliers = context.watch<CollectionCubit<Supplier>>();
    final coverDays = context.watch<PreferencesCubit>().state.coverDays;
    return Scaffold(
      appBar: AppBar(title: const Text('Reorder')),
      body: plan.isEmpty
          ? const EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'Nothing to reorder',
              message: 'Stock and open orders cover every item.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                Muted(
                  'Items at or below their reorder level, minus what is already on order. Quantities cover delivery time plus $coverDays days.',
                ),
                for (final MapEntry(:key, :value) in plan.entries)
                  _SupplierGroup(supplier: suppliers.byId(key), lines: value),
              ],
            ),
    );
  }
}

class _SupplierGroup extends StatelessWidget {
  const _SupplierGroup({required this.supplier, required this.lines});

  final Supplier? supplier;
  final List<ReorderLine> lines;

  @override
  Widget build(BuildContext context) {
    final total = lines.fold<double>(0, (sum, l) => sum + l.cost);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                supplier?.name ?? 'No supplier',
                style: context.text.titleLarge?.copyWith(fontSize: 18),
              ),
            ),
            Text(context.money(total), style: context.text.titleMedium),
          ],
        ),
        const SizedBox(height: 10),
        RowGroup(
          children: [
            for (final line in lines)
              ProductRow(
                line.product,
                trailing: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '+${Fmt.number(line.units)}',
                      style: context.text.titleLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    Text(
                      line.coverDays == null
                          ? '${line.product.quantity} left'
                          : '${line.coverDays} days left',
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (supplier != null && context.role.canOperate) ...[
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => context.push<void>(
              OrderFormPage(
                supplierId: supplier!.id,
                lines: [
                  for (final l in lines)
                    OrderLine(
                      productId: l.product.id,
                      name: l.product.name,
                      ordered: l.units,
                      unitCost: l.product.cost,
                    ),
                ],
              ),
            ),
            child: const Text('Create order'),
          ),
        ],
      ],
    );
  }
}
