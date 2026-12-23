import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/purchase_order.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/category_style.dart';
import '../widgets/form_fields.dart';
import '../widgets/movement_tile.dart';
import 'order_form_page.dart';
import 'product_page.dart';
import 'receive_page.dart';
import 'supplier_page.dart';
import '../widgets/tone_pill.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<CollectionCubit<PurchaseOrder>>().byId(orderId);
    if (order == null) return Scaffold(appBar: AppBar());
    final supplier = context.watch<CollectionCubit<Supplier>>().byId(
      order.supplierId,
    );
    final deliveries =
        context
            .watch<CollectionCubit<Movement>>()
            .items
            .where((m) => m.reference == order.number)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final late = order.isLate(DateTime.now());
    final minimum = supplier?.minimumOrder ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(order.number),
        actions: [
          if (order.isEditable && context.role.canOperate)
            IconButton(
              tooltip: 'Edit order',
              onPressed: () => context.push<void>(OrderFormPage(order: order)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.money(order.total),
                          style: context.text.headlineMedium,
                        ),
                      ),
                    ),
                    TonePill(order.status.label, color: order.status.color),
                  ],
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: order.progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: order.status.color,
                  backgroundColor: context.colors.outlineVariant,
                ),
                const SizedBox(height: 8),
                Muted(
                  '${order.receivedUnits} of ${order.orderedUnits} units received',
                ),
              ],
            ),
          ),
          if (late) ...[
            const SizedBox(height: 12),
            Callout(
              'This delivery is overdue. Ask the supplier for a new date.',
              icon: Icons.schedule_rounded,
              color: context.colors.error,
            ),
          ],
          if (order.isEditable && order.total < minimum) ...[
            const SizedBox(height: 12),
            Callout(
              'Below the minimum order of ${context.money(minimum)}. Add ${context.money(minimum - order.total)} more.',
              icon: Icons.info_outline_rounded,
              color: context.colors.tertiary,
            ),
          ],
          const SizedBox(height: 14),
          RowGroup(
            children: [
              if (supplier != null)
                InfoTile(
                  leading: const IconTile(Icons.local_shipping_outlined),
                  title: supplier.name,
                  subtitle: supplier.contact,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(SupplierPage(supplierId: supplier.id)),
                ),
              DetailRow('Created', Fmt.date(order.createdAt)),
              DetailRow('Expected', Fmt.date(order.expected)),
              DetailRow('Deliver to', context.locationName(order.locationId)),
            ],
          ),
          SectionHeader('Items (${order.lines.length})'),
          RowGroup(
            children: [
              for (final line in order.lines)
                InfoTile(
                  onTap: () => context.push<void>(
                    ProductPage(productId: line.productId),
                  ),
                  title: line.name,
                  subtitle:
                      '${line.received} of ${line.ordered} received · ${context.money(line.unitCost)} each',
                  trailing: Text(
                    context.money(line.total),
                    style: context.text.titleSmall,
                  ),
                ),
            ],
          ),
          if (deliveries.isNotEmpty) ...[
            const SectionHeader('Deliveries'),
            RowGroup(children: [for (final m in deliveries) MovementTile(m)]),
          ],
        ],
      ),
      bottomNavigationBar: _OrderActions(
        order: order,
        supplier: supplier?.name ?? 'the supplier',
      ),
    );
  }
}

class _OrderActions extends StatelessWidget {
  const _OrderActions({required this.order, required this.supplier});

  final PurchaseOrder order;
  final String supplier;

  Future<void> _cancel(BuildContext context) async {
    final desk = StockDesk.of(context);
    final confirmed = await context.confirm(
      title: 'Cancel ${order.number}?',
      message: 'The order stays in the closed list.',
      action: 'Cancel order',
    );
    if (confirmed) await desk.cancelOrder(order);
  }

  @override
  Widget build(BuildContext context) {
    final role = context.role;
    final canCancel = order.canCancel && role.canManage;
    final isDraft = order.status == OrderStatus.draft;
    final canReceive = order.isOpen && role.canOperate;
    if (!canCancel && !canReceive && !isDraft) return const SizedBox.shrink();
    return BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDraft && !role.canManage)
            const Muted(
              'A stock manager has to place this order.',
              center: true,
            )
          else
            Row(
              spacing: 12,
              children: [
                if (canCancel)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _cancel(context),
                      child: const Text('Cancel order'),
                    ),
                  ),
                if (isDraft)
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          StockDesk.of(context).placeOrder(order, supplier),
                      child: const Text('Place order'),
                    ),
                  ),
                if (canReceive)
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          context.push<void>(ReceivePage(order: order)),
                      child: const Text('Receive goods'),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
