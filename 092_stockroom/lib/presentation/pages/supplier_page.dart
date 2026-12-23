import 'package:flutter/services.dart';
import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/order_tile.dart';
import '../widgets/product_row.dart';
import 'order_form_page.dart';
import 'supplier_form_page.dart';

class SupplierPage extends StatelessWidget {
  const SupplierPage({super.key, required this.supplierId});

  final String supplierId;

  @override
  Widget build(BuildContext context) {
    final supplier = context.watch<CollectionCubit<Supplier>>().byId(
      supplierId,
    );
    if (supplier == null) return Scaffold(appBar: AppBar());
    final products = context
        .watch<CollectionCubit<Product>>()
        .items
        .where((p) => p.supplierId == supplierId)
        .toList();
    final orders =
        context
            .watch<CollectionCubit<PurchaseOrder>>()
            .items
            .where((o) => o.supplierId == supplierId)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final spent = orders
        .where((o) => o.status == OrderStatus.received)
        .fold<double>(0, (sum, o) => sum + o.total);
    void copy(String value) {
      Clipboard.setData(ClipboardData(text: value));
      context.toast('Copied $value');
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (context.role.canManage)
            IconButton(
              tooltip: 'Edit supplier',
              onPressed: () =>
                  context.push<void>(SupplierFormPage(supplier: supplier)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            spacing: 14,
            children: [
              Avatar(supplier.name, size: 60),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(supplier.name, style: context.text.headlineSmall),
                    Muted(supplier.contact),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Lead time',
                  value: '${supplier.leadDays} days',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Minimum order',
                  value: context.money(supplier.minimumOrder, decimals: 0),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Received',
                  value: context.money(spent, decimals: 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          RowGroup(
            children: [
              InfoTile(
                leading: const IconTile(Icons.mail_outline_rounded),
                title: supplier.email,
                trailing: const Icon(Icons.copy_rounded, size: 18),
                onTap: () => copy(supplier.email),
              ),
              InfoTile(
                leading: const IconTile(Icons.call_outlined),
                title: supplier.phone,
                trailing: const Icon(Icons.copy_rounded, size: 18),
                onTap: () => copy(supplier.phone),
              ),
            ],
          ),
          SectionHeader(
            'Orders (${orders.length})',
            actionLabel: context.role.canOperate ? 'New order' : null,
            onAction: () =>
                context.push<void>(OrderFormPage(supplierId: supplierId)),
          ),
          if (orders.isEmpty)
            const AppCard(child: Text('No orders yet.'))
          else
            RowGroup(children: [for (final o in orders) OrderTile(o)]),
          SectionHeader('Items (${products.length})'),
          if (products.isEmpty)
            const AppCard(child: Text('No items from this supplier.'))
          else
            RowGroup(children: [for (final p in products) ProductRow(p)]),
        ],
      ),
    );
  }
}
